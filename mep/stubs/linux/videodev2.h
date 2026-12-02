/*
 * Minimal Video4Linux2 stub for host-side syntax checking.
 *
 * DO NOT rely on these values. It declares just enough of the V4L2 uAPI for
 * mep/check_syntax.sh to compile the lecture sources on a non-Linux host,
 * where <linux/videodev2.h> does not exist. On the Raspberry Pi the real
 * kernel header is used instead.
 *
 * Reference: https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/
 */

#ifndef MEP_STUBS_LINUX_VIDEODEV2_H_
#define MEP_STUBS_LINUX_VIDEODEV2_H_

#include <stdint.h>

#include <sys/time.h>

#ifdef __cplusplus
extern "C" {
#endif

#define v4l2_fourcc(a, b, c, d)                                        \
    ((uint32_t) (a) | ((uint32_t) (b) << 8) | ((uint32_t) (c) << 16) | \
     ((uint32_t) (d) << 24))

#define V4L2_PIX_FMT_MJPEG v4l2_fourcc('M', 'J', 'P', 'G')
#define V4L2_PIX_FMT_YUYV v4l2_fourcc('Y', 'U', 'Y', 'V')

#define V4L2_CAP_VIDEO_CAPTURE 0x00000001
#define V4L2_CAP_STREAMING 0x04000000
#define V4L2_CAP_DEVICE_CAPS 0x80000000

#define V4L2_BUF_TYPE_VIDEO_CAPTURE 1
#define V4L2_MEMORY_MMAP 1
#define V4L2_FIELD_ANY 0

struct v4l2_capability {
    uint8_t driver[16];
    uint8_t card[32];
    uint8_t bus_info[32];
    uint32_t version;
    uint32_t capabilities;
    uint32_t device_caps;
    uint32_t reserved[3];
};

struct v4l2_pix_format {
    uint32_t width;
    uint32_t height;
    uint32_t pixelformat;
    uint32_t field;
    uint32_t bytesperline;
    uint32_t sizeimage;
    uint32_t colorspace;
    uint32_t priv;
};

struct v4l2_format {
    uint32_t type;
    union {
        struct v4l2_pix_format pix;
        uint8_t raw_data[200];
    } fmt;
};

struct v4l2_requestbuffers {
    uint32_t count;
    uint32_t type;
    uint32_t memory;
    uint32_t capabilities;
    uint32_t reserved[1];
};

struct v4l2_buffer {
    uint32_t index;
    uint32_t type;
    uint32_t bytesused;
    uint32_t flags;
    uint32_t field;
    struct timeval timestamp;
    uint32_t sequence;
    uint32_t memory;
    union {
        uint32_t offset;
        unsigned long userptr;
    } m;
    uint32_t length;
    uint32_t reserved2;
    uint32_t reserved;
};

struct v4l2_streamparm {
    uint32_t type;
    uint8_t raw_data[200];
};

/*
 * The real header builds these with _IOR/_IOWR macros. Host-side we only need
 * distinct constants: the ioctl calls are never actually issued here.
 */
#define VIDIOC_QUERYCAP 0x80685600
#define VIDIOC_S_FMT 0xc0d05605
#define VIDIOC_G_FMT 0xc0d05604
#define VIDIOC_REQBUFS 0xc0145608
#define VIDIOC_QUERYBUF 0xc0585609
#define VIDIOC_QBUF 0xc058560f
#define VIDIOC_DQBUF 0xc0585611
#define VIDIOC_STREAMON 0x40045612
#define VIDIOC_STREAMOFF 0x40045613

#ifdef __cplusplus
} /* extern "C" */
#endif

#endif /* MEP_STUBS_LINUX_VIDEODEV2_H_ */
