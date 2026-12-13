#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>
#include <linux/gpio.h>
#include <linux/i2c-dev.h>
#include <sound/asound.h>

static int gpio_hold_high(const char *chip, unsigned int line) {
    int cfd = open(chip, O_RDWR);
    if (cfd < 0) { perror(chip); return -1; }
    struct gpio_v2_line_request req;
    memset(&req, 0, sizeof(req));
    req.offsets[0] = line;
    req.num_lines = 1;
    req.config.flags = GPIO_V2_LINE_FLAG_OUTPUT;
    strncpy(req.consumer, "alsa_test", sizeof(req.consumer) - 1);
    if (ioctl(cfd, GPIO_V2_GET_LINE_IOCTL, &req) < 0) {
        perror("GPIO_V2_GET_LINE_IOCTL");
        close(cfd);
        return -1;
    }
    close(cfd);
    struct gpio_v2_line_values vals = { .bits = 1, .mask = 1 };
    if (ioctl(req.fd, GPIO_V2_LINE_SET_VALUES_IOCTL, &vals) < 0) {
        perror("GPIO_V2_LINE_SET_VALUES_IOCTL");
        close(req.fd);
        return -1;
    }
    printf("GPIO %s line %u = HIGH\n", chip, line);
    return req.fd;
}

static void tfa_dump(void) {
    int fd = open("/dev/i2c-1", O_RDWR);
    if (fd < 0) { perror("open /dev/i2c-1"); return; }
    if (ioctl(fd, I2C_SLAVE_FORCE, 0x34) < 0) { perror("I2C_SLAVE_FORCE"); close(fd); return; }
    const uint8_t regs[] = {0x00,0x01,0x02,0x03,0x04,0x05,0x06,0x07,0x08,0x09,0x0a,0x41,0x46,0x47,0x48,0x49};
    for (size_t i = 0; i < sizeof(regs); i++) {
        uint8_t r = regs[i], b[2] = {0, 0};
        if (write(fd, &r, 1) == 1 && read(fd, b, 2) == 2)
            printf("TFA reg 0x%02x = 0x%04x\n", r, (b[0] << 8) | b[1]);
        else
            printf("TFA reg 0x%02x = ERR\n", r);
    }
    close(fd);
}

static int ctl_set_by_name(int ctl_fd, const char *name, long val, const char *enum_str) {
    struct snd_ctl_elem_list list;
    memset(&list, 0, sizeof(list));
    if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_LIST, &list) < 0) {
        perror("ELEM_LIST count");
        return -1;
    }
    struct snd_ctl_elem_id *ids = calloc(list.count, sizeof(*ids));
    if (!ids) return -1;
    list.space = list.count;
    list.pids = ids;
    if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_LIST, &list) < 0) {
        perror("ELEM_LIST");
        free(ids);
        return -1;
    }

    int found = -1;
    for (unsigned int i = 0; i < list.used; i++) {
        if (strcmp((const char *)ids[i].name, name) == 0) {
            struct snd_ctl_elem_info info;
            memset(&info, 0, sizeof(info));
            info.id = ids[i];
            if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_INFO, &info) < 0) {
                perror("ELEM_INFO");
                break;
            }
            struct snd_ctl_elem_value ev;
            memset(&ev, 0, sizeof(ev));
            ev.id = ids[i];
            if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_READ, &ev) < 0) {
                perror("ELEM_READ");
                break;
            }
            if (info.type == SNDRV_CTL_ELEM_TYPE_ENUMERATED) {
                unsigned int item = (unsigned int)val;
                if (enum_str) {
                    for (unsigned int k = 0; k < info.value.enumerated.items; k++) {
                        info.value.enumerated.item = k;
                        if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_INFO, &info) == 0 &&
                            strcmp(info.value.enumerated.name, enum_str) == 0) {
                            item = k;
                            break;
                        }
                    }
                }
                for (unsigned int c = 0; c < info.count; c++)
                    ev.value.enumerated.item[c] = item;
            } else {
                for (unsigned int c = 0; c < info.count; c++)
                    ev.value.integer.value[c] = val;
            }
            if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_WRITE, &ev) < 0) {
                fprintf(stderr, "ELEM_WRITE '%s' failed: %s\n", name, strerror(errno));
            } else {
                printf("SET '%s' = %ld%s%s\n", name, val,
                       enum_str ? " / " : "", enum_str ? enum_str : "");
                found = 0;
            }
            break;
        }
    }
    if (found < 0)
        fprintf(stderr, "Control not found: '%s'\n", name);
    free(ids);
    return found;
}

static void ctl_list(int ctl_fd, const char *filter) {
    struct snd_ctl_elem_list list;
    memset(&list, 0, sizeof(list));
    if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_LIST, &list) < 0) {
        perror("ELEM_LIST");
        return;
    }
    struct snd_ctl_elem_id *ids = calloc(list.count, sizeof(*ids));
    list.space = list.count;
    list.pids = ids;
    if (ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_LIST, &list) < 0) {
        perror("ELEM_LIST");
        free(ids);
        return;
    }
    printf("Total mixer controls: %u\n", list.used);
    for (unsigned int i = 0; i < list.used; i++) {
        const char *n = (const char *)ids[i].name;
        if (filter && !strstr(n, filter)) continue;
        struct snd_ctl_elem_info info;
        memset(&info, 0, sizeof(info));
        info.id = ids[i];
        ioctl(ctl_fd, SNDRV_CTL_IOCTL_ELEM_INFO, &info);
        printf("[%3u] type=%d count=%u '%s'\n", ids[i].numid, info.type, info.count, n);
    }
    free(ids);
}

static void param_set_mask(struct snd_pcm_hw_params *p, int var, unsigned int bit) {
    struct snd_mask *m = &p->masks[var - SNDRV_PCM_HW_PARAM_FIRST_MASK];
    memset(m->bits, 0, sizeof(m->bits));
    m->bits[bit / 32] |= (1U << (bit % 32));
}

static void param_set_min_max(struct snd_pcm_hw_params *p, int var, unsigned int min, unsigned int max) {
    struct snd_interval *i = &p->intervals[var - SNDRV_PCM_HW_PARAM_FIRST_INTERVAL];
    i->min = min;
    i->max = max;
    i->openmin = 0;
    i->openmax = 0;
    i->integer = 1;
    i->empty = 0;
}

static void param_init(struct snd_pcm_hw_params *p) {
    memset(p, 0, sizeof(*p));
    for (int i = SNDRV_PCM_HW_PARAM_FIRST_MASK; i <= SNDRV_PCM_HW_PARAM_LAST_MASK; i++) {
        struct snd_mask *m = &p->masks[i - SNDRV_PCM_HW_PARAM_FIRST_MASK];
        memset(m->bits, 0xff, sizeof(m->bits));
    }
    for (int i = SNDRV_PCM_HW_PARAM_FIRST_INTERVAL; i <= SNDRV_PCM_HW_PARAM_LAST_INTERVAL; i++) {
        struct snd_interval *iv = &p->intervals[i - SNDRV_PCM_HW_PARAM_FIRST_INTERVAL];
        iv->min = 0;
        iv->max = ~0U;
    }
    p->rmask = ~0U;
    p->cmask = 0;
    p->info = ~0U;
}

static int play_tone(const char *pcm_dev, int freq_hz, int duration_ms) {
    int fd = open(pcm_dev, O_RDWR);
    if (fd < 0) {
        perror("open pcm");
        return -1;
    }

    struct snd_pcm_hw_params hw;
    param_init(&hw);
    param_set_mask(&hw, SNDRV_PCM_HW_PARAM_ACCESS, SNDRV_PCM_ACCESS_RW_INTERLEAVED);
    param_set_mask(&hw, SNDRV_PCM_HW_PARAM_FORMAT, SNDRV_PCM_FORMAT_S16_LE);
    param_set_mask(&hw, SNDRV_PCM_HW_PARAM_SUBFORMAT, SNDRV_PCM_SUBFORMAT_STD);
    param_set_min_max(&hw, SNDRV_PCM_HW_PARAM_CHANNELS, 2, 2);
    param_set_min_max(&hw, SNDRV_PCM_HW_PARAM_RATE, 48000, 48000);
    param_set_min_max(&hw, SNDRV_PCM_HW_PARAM_PERIOD_SIZE, 960, 960);
    param_set_min_max(&hw, SNDRV_PCM_HW_PARAM_PERIODS, 4, 4);

    if (ioctl(fd, SNDRV_PCM_IOCTL_HW_PARAMS, &hw) < 0) {
        perror("HW_PARAMS");
        close(fd);
        return -1;
    }

    struct snd_pcm_sw_params sw;
    memset(&sw, 0, sizeof(sw));
    sw.tstamp_mode = SNDRV_PCM_TSTAMP_NONE;
    sw.period_step = 1;
    sw.avail_min = 960;
    sw.start_threshold = 960 * 4;
    sw.stop_threshold = 960 * 4;
    sw.silence_threshold = 0;
    sw.silence_size = 0;
    sw.boundary = 960 * 4;
    while (sw.boundary * 2 <= (1UL << 30)) sw.boundary *= 2;
    if (ioctl(fd, SNDRV_PCM_IOCTL_SW_PARAMS, &sw) < 0) {
        perror("SW_PARAMS");
        close(fd);
        return -1;
    }

    if (ioctl(fd, SNDRV_PCM_IOCTL_PREPARE) < 0) {
        perror("PREPARE");
        close(fd);
        return -1;
    }

    printf("Playing %d Hz tone on %s for %d ms...\n", freq_hz, pcm_dev, duration_ms);
    int16_t buf[960 * 2];
    int total_frames = (48000 * duration_ms) / 1000;
    int frame_idx = 0;
    while (frame_idx < total_frames) {
        int n = total_frames - frame_idx;
        if (n > 960) n = 960;
        for (int i = 0; i < n; i++) {
            double t = (double)(frame_idx + i) / 48000.0;
            int16_t s = (int16_t)(16000.0 * sin(2.0 * 3.141592653589793 * freq_hz * t));
            buf[2 * i] = s;
            buf[2 * i + 1] = s;
        }
        struct snd_xferi xfer;
        memset(&xfer, 0, sizeof(xfer));
        xfer.buf = buf;
        xfer.frames = n;
        if (ioctl(fd, SNDRV_PCM_IOCTL_WRITEI_FRAMES, &xfer) < 0) {
            if (errno == EPIPE) {
                if (ioctl(fd, SNDRV_PCM_IOCTL_PREPARE) < 0) {
                    perror("PREPARE after EPIPE");
                    break;
                }
                continue;
            }
            perror("WRITEI_FRAMES");
            break;
        }
        frame_idx += (int)xfer.result;
    }

    ioctl(fd, SNDRV_PCM_IOCTL_DRAIN);
    close(fd);
    printf("Done!\n");
    return 0;
}

int main(int argc, char **argv) {
    int ctl = open("/dev/snd/controlC0", O_RDWR);
    if (ctl < 0) {
        perror("open /dev/snd/controlC0");
        return 1;
    }

    if (argc < 2 || strcmp(argv[1], "list") == 0) {
        ctl_list(ctl, argc >= 3 ? argv[2] : NULL);
    } else if (strcmp(argv[1], "set") == 0 && argc >= 4) {
        char *end = NULL;
        long v = strtol(argv[3], &end, 0);
        if (end && *end == '\0')
            ctl_set_by_name(ctl, argv[2], v, NULL);
        else
            ctl_set_by_name(ctl, argv[2], 0, argv[3]);
    } else if (strcmp(argv[1], "tfa") == 0) {
        tfa_dump();
    } else if (strcmp(argv[1], "speaker") == 0) {
        ctl_set_by_name(ctl, "Amp Input", 0, "Left");
        ctl_set_by_name(ctl, "QUAT_MI2S_RX Audio Mixer MultiMedia1", 1, NULL);
        play_tone("/dev/snd/pcmC0D0p", 440, 2000);
        ctl_set_by_name(ctl, "QUAT_MI2S_RX Audio Mixer MultiMedia1", 0, NULL);
    } else if (strcmp(argv[1], "ear") == 0) {
        int gfd = gpio_hold_high("/dev/gpiochip0", 31);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia2", 1, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "RX INT0_2 MUX", 0, "RX0");
        ctl_set_by_name(ctl, "RX INT0 INTERP", 0, "RX INT0 MIX2");
        ctl_set_by_name(ctl, "RX INT0 DEM MUX", 0, "CLSH_DSM_OUT");
        ctl_set_by_name(ctl, "RX0 Mix Digital Volume", 84, NULL);
        ctl_set_by_name(ctl, "RX0 Digital Volume", 84, NULL);
        ctl_set_by_name(ctl, "EAR PA Volume", 0, NULL);
        play_tone("/dev/snd/pcmC0D1p", 440, 2000);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia2", 0, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "ZERO");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "ZERO");
        if (gfd >= 0) close(gfd);
    } else if (strcmp(argv[1], "lo1") == 0) {
        int gfd = gpio_hold_high("/dev/gpiochip0", 31);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia1", 1, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "RX INT3_1 MIX1 INP0", 0, "RX0");
        ctl_set_by_name(ctl, "RX INT3 INTERP", 0, "RX INT3 MIX2");
        ctl_set_by_name(ctl, "RX3 Digital Volume", 84, NULL);
        ctl_set_by_name(ctl, "LINEOUT1 Volume", 0, NULL);
        play_tone("/dev/snd/pcmC0D0p", 440, 2000);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia1", 0, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "ZERO");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "ZERO");
        if (gfd >= 0) close(gfd);
    } else if (strcmp(argv[1], "ear3") == 0) {
        int gfd = gpio_hold_high("/dev/gpiochip0", 31);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia3", 1, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "RX INT0_1 MIX1 INP0", 0, "RX0");
        ctl_set_by_name(ctl, "RX INT0 INTERP", 0, "RX INT0 MIX2");
        ctl_set_by_name(ctl, "RX INT0 DEM MUX", 0, "CLSH_DSM_OUT");
        ctl_set_by_name(ctl, "RX0 Digital Volume", 84, NULL);
        ctl_set_by_name(ctl, "EAR PA Volume", 4, NULL);
        play_tone("/dev/snd/pcmC0D2p", 440, 2000);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia3", 0, NULL);
        ctl_set_by_name(ctl, "SLIM RX0 MUX", 0, "ZERO");
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "ZERO");
        if (gfd >= 0) close(gfd);
    } else if (strcmp(argv[1], "hp") == 0) {
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia1", 1, NULL);
        ctl_set_by_name(ctl, "SLIM RX1 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "SLIM RX2 MUX", 0, "AIF4_PB");
        ctl_set_by_name(ctl, "RX INT1_1 MIX1 INP0", 0, "RX1");
        ctl_set_by_name(ctl, "RX INT2_1 MIX1 INP0", 0, "RX2");
        ctl_set_by_name(ctl, "RX INT1 INTERP", 0, "RX INT1 MIX2");
        ctl_set_by_name(ctl, "RX INT2 INTERP", 0, "RX INT2 MIX2");
        ctl_set_by_name(ctl, "RX INT1 DEM MUX", 0, "CLSH_DSM_OUT");
        ctl_set_by_name(ctl, "RX INT2 DEM MUX", 0, "CLSH_DSM_OUT");
        ctl_set_by_name(ctl, "RX1 Digital Volume", 84, NULL);
        ctl_set_by_name(ctl, "RX2 Digital Volume", 84, NULL);
        play_tone("/dev/snd/pcmC0D0p", 440, 2000);
        ctl_set_by_name(ctl, "SLIMBUS_6_RX Audio Mixer MultiMedia1", 0, NULL);
    } else {
        fprintf(stderr, "Usage: %s [list [filter] | set <name> <val> | speaker | ear | hp]\n", argv[0]);
    }

    close(ctl);
    return 0;
}
