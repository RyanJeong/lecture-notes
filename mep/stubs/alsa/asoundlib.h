/*
 * Minimal ALSA stub for host-side syntax checking.
 *
 * DO NOT rely on these values. It declares just enough of the alsa-lib PCM
 * capture API for mep/check_syntax.sh to compile the lecture sources on a
 * non-Linux host, where <alsa/asoundlib.h> does not exist. On the Raspberry
 * Pi the real header from libasound2-dev is used instead.
 *
 * Reference: https://www.alsa-project.org/alsa-doc/alsa-lib/pcm.html
 */

#ifndef MEP_STUBS_ALSA_ASOUNDLIB_H_
#define MEP_STUBS_ALSA_ASOUNDLIB_H_

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct _snd_pcm snd_pcm_t;
typedef struct _snd_pcm_hw_params snd_pcm_hw_params_t;
typedef long snd_pcm_sframes_t;
typedef unsigned long snd_pcm_uframes_t;

typedef enum {
    SND_PCM_STREAM_PLAYBACK = 0,
    SND_PCM_STREAM_CAPTURE = 1
} snd_pcm_stream_t;

typedef enum { SND_PCM_ACCESS_RW_INTERLEAVED = 3 } snd_pcm_access_t;

typedef enum { SND_PCM_FORMAT_S16_LE = 2 } snd_pcm_format_t;

const char *snd_strerror(int errnum);

int snd_pcm_open(snd_pcm_t **pcm, const char *name, snd_pcm_stream_t stream,
                 int mode);
int snd_pcm_close(snd_pcm_t *pcm);
int snd_pcm_prepare(snd_pcm_t *pcm);
int snd_pcm_drop(snd_pcm_t *pcm);
int snd_pcm_recover(snd_pcm_t *pcm, int err, int silent);
snd_pcm_sframes_t snd_pcm_readi(snd_pcm_t *pcm, void *buffer,
                                snd_pcm_uframes_t size);

/* The simple setup path: one call instead of the hw_params sequence. */
int snd_pcm_set_params(snd_pcm_t *pcm, snd_pcm_format_t format,
                       snd_pcm_access_t access, unsigned int channels,
                       unsigned int rate, int soft_resample,
                       unsigned int latency);

int snd_pcm_hw_params_malloc(snd_pcm_hw_params_t **params);
void snd_pcm_hw_params_free(snd_pcm_hw_params_t *params);
int snd_pcm_hw_params_any(snd_pcm_t *pcm, snd_pcm_hw_params_t *params);
int snd_pcm_hw_params_set_access(snd_pcm_t *pcm, snd_pcm_hw_params_t *params,
                                 snd_pcm_access_t access);
int snd_pcm_hw_params_set_format(snd_pcm_t *pcm, snd_pcm_hw_params_t *params,
                                 snd_pcm_format_t format);
int snd_pcm_hw_params_set_channels(snd_pcm_t *pcm, snd_pcm_hw_params_t *params,
                                   unsigned int channels);
int snd_pcm_hw_params_set_rate_near(snd_pcm_t *pcm, snd_pcm_hw_params_t *params,
                                    unsigned int *rate, int *dir);
int snd_pcm_hw_params_set_period_size_near(snd_pcm_t *pcm,
                                           snd_pcm_hw_params_t *params,
                                           snd_pcm_uframes_t *frames, int *dir);
int snd_pcm_hw_params(snd_pcm_t *pcm, snd_pcm_hw_params_t *params);
int snd_pcm_hw_params_get_period_size(const snd_pcm_hw_params_t *params,
                                      snd_pcm_uframes_t *frames, int *dir);

#ifdef __cplusplus
} /* extern "C" */
#endif

#endif /* MEP_STUBS_ALSA_ASOUNDLIB_H_ */
