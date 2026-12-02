/*
 * Minimal spidev stub for host-side syntax checking.
 *
 * DO NOT rely on these values. It declares just enough of the Linux spidev
 * uAPI for mep/check_syntax.sh to compile the lecture sources on a non-Linux
 * host, where <linux/spi/spidev.h> does not exist. On the Raspberry Pi the
 * real kernel header is used instead.
 *
 * Reference: https://www.kernel.org/doc/html/latest/spi/spidev.html
 */

#ifndef MEP_STUBS_LINUX_SPI_SPIDEV_H_
#define MEP_STUBS_LINUX_SPI_SPIDEV_H_

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* One full-duplex segment. The kernel reads tx_buf and fills rx_buf. */
struct spi_ioc_transfer {
  uint64_t tx_buf;
  uint64_t rx_buf;
  uint32_t len;
  uint32_t speed_hz;
  uint16_t delay_usecs;
  uint8_t bits_per_word;
  uint8_t cs_change;
  uint8_t tx_nbits;
  uint8_t rx_nbits;
  uint8_t word_delay_usecs;
  uint8_t pad;
};

/* Clock polarity and phase. MCP3008 works with mode 0. */
#define SPI_CPHA 0x01
#define SPI_CPOL 0x02
#define SPI_MODE_0 (0 | 0)
#define SPI_MODE_1 (0 | SPI_CPHA)
#define SPI_MODE_2 (SPI_CPOL | 0)
#define SPI_MODE_3 (SPI_CPOL | SPI_CPHA)

/* Configuration ioctls. The real values are built by _IOW(); the stub only
 * has to give the compiler an integral constant of the right kind. */
#define SPI_IOC_WR_MODE 0x40016b01
#define SPI_IOC_RD_MODE 0x80016b01
#define SPI_IOC_WR_BITS_PER_WORD 0x40016b03
#define SPI_IOC_RD_BITS_PER_WORD 0x80016b03
#define SPI_IOC_WR_MAX_SPEED_HZ 0x40046b04
#define SPI_IOC_RD_MAX_SPEED_HZ 0x80046b04

/* Transfer ioctl: the segment count is encoded into the request number. */
#define SPI_IOC_MESSAGE(N) (0x40006b00 + ((N) * sizeof(struct spi_ioc_transfer)))

#ifdef __cplusplus
}
#endif

#endif /* MEP_STUBS_LINUX_SPI_SPIDEV_H_ */
