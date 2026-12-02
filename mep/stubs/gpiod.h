/*
 * Minimal libgpiod v2 stub for host-side syntax checking.
 *
 * DO NOT link against this. It declares just enough of the libgpiod v2 API
 * for mep/check_syntax.sh to compile the lecture sources on an x86 CI runner,
 * where the real <gpiod.h> is absent. On the Raspberry Pi the real header
 * from libgpiod-dev is used instead.
 *
 * v2 replaced the v1 line handle with a request object: a line is configured
 * through settings/line-config/request-config and then claimed in one call.
 *
 * Reference: https://libgpiod.readthedocs.io/
 */

#ifndef MEP_STUBS_GPIOD_H_
#define MEP_STUBS_GPIOD_H_

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

struct gpiod_chip;
struct gpiod_line_settings;
struct gpiod_line_config;
struct gpiod_request_config;
struct gpiod_line_request;
struct gpiod_line_info;
struct gpiod_edge_event;
struct gpiod_edge_event_buffer;

enum gpiod_line_direction {
  GPIOD_LINE_DIRECTION_AS_IS = 1,
  GPIOD_LINE_DIRECTION_INPUT = 2,
  GPIOD_LINE_DIRECTION_OUTPUT = 3
};

enum gpiod_line_value {
  GPIOD_LINE_VALUE_ERROR = -1,
  GPIOD_LINE_VALUE_INACTIVE = 0,
  GPIOD_LINE_VALUE_ACTIVE = 1
};

enum gpiod_line_edge {
  GPIOD_LINE_EDGE_NONE = 1,
  GPIOD_LINE_EDGE_RISING = 2,
  GPIOD_LINE_EDGE_FALLING = 3,
  GPIOD_LINE_EDGE_BOTH = 4
};

enum gpiod_line_bias {
  GPIOD_LINE_BIAS_AS_IS = 1,
  GPIOD_LINE_BIAS_DISABLED = 3,
  GPIOD_LINE_BIAS_PULL_UP = 4,
  GPIOD_LINE_BIAS_PULL_DOWN = 5
};

/* Chip open / close - v2 takes the device path, not a bare name */
struct gpiod_chip *gpiod_chip_open(const char *path);
void gpiod_chip_close(struct gpiod_chip *chip);

/* Line settings */
struct gpiod_line_settings *gpiod_line_settings_new(void);
void gpiod_line_settings_free(struct gpiod_line_settings *settings);
int gpiod_line_settings_set_direction(struct gpiod_line_settings *settings,
                                      enum gpiod_line_direction direction);
int gpiod_line_settings_set_output_value(struct gpiod_line_settings *settings,
                                         enum gpiod_line_value value);
int gpiod_line_settings_set_edge_detection(struct gpiod_line_settings *settings,
                                           enum gpiod_line_edge edge);
int gpiod_line_settings_set_bias(struct gpiod_line_settings *settings,
                                 enum gpiod_line_bias bias);

/* Line configuration */
struct gpiod_line_config *gpiod_line_config_new(void);
void gpiod_line_config_free(struct gpiod_line_config *config);
int gpiod_line_config_add_line_settings(struct gpiod_line_config *config,
                                        const unsigned int *offsets,
                                        size_t num_offsets,
                                        struct gpiod_line_settings *settings);

/* Request configuration */
struct gpiod_request_config *gpiod_request_config_new(void);
void gpiod_request_config_free(struct gpiod_request_config *config);
void gpiod_request_config_set_consumer(struct gpiod_request_config *config,
                                       const char *consumer);

/* Claiming lines and doing I/O */
struct gpiod_line_request *gpiod_chip_request_lines(
    struct gpiod_chip *chip, struct gpiod_request_config *req_cfg,
    struct gpiod_line_config *line_cfg);
void gpiod_line_request_release(struct gpiod_line_request *request);
enum gpiod_line_value gpiod_line_request_get_value(
    struct gpiod_line_request *request, unsigned int offset);
int gpiod_line_request_set_value(struct gpiod_line_request *request,
                                 unsigned int offset,
                                 enum gpiod_line_value value);

/* Line introspection - lets a program confirm it has the line it means */
struct gpiod_line_info *gpiod_chip_get_line_info(struct gpiod_chip *chip,
                                                 unsigned int offset);
void gpiod_line_info_free(struct gpiod_line_info *info);
const char *gpiod_line_info_get_name(struct gpiod_line_info *info);
const char *gpiod_line_info_get_consumer(struct gpiod_line_info *info);
int gpiod_line_info_is_used(struct gpiod_line_info *info);

/* Edge events */
int gpiod_line_request_wait_edge_events(struct gpiod_line_request *request,
                                        long timeout_ns);
int gpiod_line_request_read_edge_events(struct gpiod_line_request *request,
                                        struct gpiod_edge_event_buffer *buffer,
                                        size_t max_events);

#ifdef __cplusplus
}
#endif

#endif /* MEP_STUBS_GPIOD_H_ */
