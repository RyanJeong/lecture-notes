/*
 * Minimal lgpio stub for host-side syntax checking.
 *
 * DO NOT link against this. It declares just enough of the lgpio API for
 * mep/check_syntax.sh to compile the lecture sources on an x86 CI runner,
 * where the real <lgpio.h> is absent. On the Raspberry Pi the real header
 * from the lg package is used instead.
 *
 * lgpio is used for the labs that need microsecond timing (HC-SR04) or
 * hardware PWM, which the libgpiod v1 API does not expose.
 *
 * Reference: https://abyz.me.uk/lg/lgpio.html
 */

#ifndef MEP_STUBS_LGPIO_H_
#define MEP_STUBS_LGPIO_H_

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Chip handling */
int lgGpiochipOpen(int gpioDev);
int lgGpiochipClose(int handle);

/* Line claiming */
int lgGpioClaimInput(int handle, int lFlags, int gpio);
int lgGpioClaimOutput(int handle, int lFlags, int gpio, int level);
int lgGpioFree(int handle, int gpio);

/* Line I/O */
int lgGpioRead(int handle, int gpio);
int lgGpioWrite(int handle, int gpio, int level);

/* Timed output */
int lgTxPulse(int handle, int gpio, int pulse_on, int pulse_off,
              int pulse_offset, int pulse_cycles);
int lgTxPwm(int handle, int gpio, float pwmFrequency, float pwmDutyCycle,
            int pwmOffset, int pwmCycles);

/* Timing helpers */
void lguSleep(double sleepSecs);
uint64_t lguTimestamp(void);

/* Line flags */
#define LG_SET_PULL_UP 32
#define LG_SET_PULL_DOWN 64
#define LG_SET_PULL_NONE 128

/* Error codes */
#define LG_OKAY 0

#ifdef __cplusplus
}
#endif

#endif /* MEP_STUBS_LGPIO_H_ */
