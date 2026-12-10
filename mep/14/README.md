<!-- _class: lead -->

# 마이크로임베디드프로그래밍

## 실습 5 - 오디오 시각화와 녹음

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 실습 5 - 목표 (Goals)

- **표본 수집**: USB 마이크에서 PCM 스트림을 연속 수집하는 드라이버 제어
- **레벨 미터**: 음향 신호의 실효 진폭(RMS)을 계산하여 터미널에 실시간 막대 그래프로 시각화
- **파일 녹음**: 수집된 표본을 표준 WAV 컨테이너로 직렬화하여 파일로 저장하고 재생 검증

| 프로그램 | 주요 동작 및 기능 |
| :--- | :--- |
| `00_audio_visualizer.cc` | 오디오 입력 레벨을 실시간 dBFS 막대로 시각화 |
| `01_wav_record.cc` | Ctrl-C 입력 시까지 PCM 음원을 WAV 파일로 녹음 |

- **저수준 API 직접 제어**: 프레임워크 래퍼 없이 Linux 표준 ALSA 라이브러리 호출
- **공용 헤더 연계**: 비동기 정지 처리에 `signal_stop.hpp` 활용

---

## 실습 5 - 센서 입력과의 차이 (What Changes)

| 비교 항목 | 센서 입력(실습 3~4) | 오디오 스트리밍(실습 5) |
| :--- | :--- | :--- |
| **데이터 발생량** | 1회 수 바이트 수준 | 초당 16,000 표본(32,000바이트) |
| **수집 시점** | 소프트웨어 폴링 주기 | 하드웨어 표본화 주파수 클록 |
| **지연 영향** | 수집 지연만 발생(손실 없음) | 버퍼 넘침으로 표본 손실(오버런) |
| **버퍼링 방식** | 별도 버퍼 불필요 | 커널 링 버퍼 누적 필수 |

- **오버런(Overrun)**: 처리 속도가 입력 속도를 따라가지 못해 드라이버 버퍼가 넘치는 현상
- **수집 방식 변화**: 프로그램이 정한 주기의 폴링에서 하드웨어 클록 속도의 스트림 수집으로 변화

---

## 실습 5 - PCM 기초 (Pulse Code Modulation)

![h:230 center](img/00-pcm.png)

- **PCM(Pulse Code Modulation)**: 아날로그 음성 신호를 주기적으로 표본화하여 정수로 양자화하는 디지털 표현
- **표본(Sample)**: 특정 측정 시점의 신호 크기를 나타내는 단일 정수값

| 매개변수 | 개념 정의 | 실습 설정값 |
| :--- | :--- | :--- |
| **표본화 주파수** | 1초당 신호 측정 횟수 | 16,000Hz(16kHz) |
| **비트 깊이** | 표본당 할당 비트 수 | 16비트 부호 정수(`S16_LE`) |
| **채널 수** | 동시 입력 신호 선로 수 | 1채널(Mono) |

- **표본 수치 범위**: 16비트 부호 있는 정수(-32,768 ~ 32,767)
- **초당 데이터 전송량**: 16,000Hz × 2바이트 × 1채널 = 32,000바이트/초

---

## 실습 5 - PCM 기초 (Pulse Code Modulation) (Cont'd)

### 프레임과 버퍼 (Frames and Buffers)

![h:300 center](img/01-frame.png)

- **프레임(Frame)**: 동일 시점의 모든 채널 표본 묶음(모노 채널의 경우 표본 1개 = 2바이트)
  - ALSA API의 데이터 크기 및 반환 단위는 바이트가 아닌 프레임 수 기준
- **링 버퍼(Ring Buffer)**: 드라이버가 수집한 프레임을 보관하는 순환 큐 버퍼
- **주기(Period)**: 하드웨어가 인터럽트를 발생시켜 프로그램을 깨우는 단위 프레임 크기
- **지연 시간(Latency)**: 링 버퍼 전체의 버퍼링 시간(실습 설정: `kLatencyUs` = 100ms)
- **읽기 단위**: `snd_pcm_readi()` 호출당 1,024프레임(`kPeriod`, 64ms 분량)씩 일괄 처리

---

## 실습 5 - ALSA란 (Advanced Linux Sound Architecture)

- **ALSA**: Linux 표준 오디오 서브시스템
  - 구성: 커널 드라이버 + `libasound` 사용자 라이브러리
- **커널 장치 노드**: `/dev/snd/pcmC3D0c` 형식으로 노출
  - 예: 카드 3, 장치 0, 캡처(`c`)
- **장치 식별자**: `hw:<카드>,<장치>` 또는 `plughw:<카드>,<장치>`

| 장치 식별자 | 드라이버 동작 특성 |
| :--- | :--- |
| **`hw`** | 하드웨어 지원 규격만 허용(불일치 시 실패) |
| **`plughw`** | 표본화 주파수·채널 불일치 시 소프트웨어 자동 변환 |

---

## 실습 5 - ALSA란 (Advanced Linux Sound Architecture) (Cont'd)

- **실습 표준**: **`plughw`** 채택
  - 이유: 마이크마다 다른 하드웨어 규격을 수용
  - 예: 48kHz 전용 마이크에 16kHz 요청
  - `hw`는 실패, `plughw`는 자동 리샘플링으로 성공
- **리샘플링(Resampling)**: 초당 표본 수를 다른 값으로 변환
  - 조건: 하드웨어 주파수와 응용 프로그램의 요청 주파수가 다를 때
  - 방법: 표본 사이 값을 수학적 보간으로 계산
  - 주체: `libasound` 플러그인이 CPU 연산으로 처리

---

## 실습 5 - 장치 지정 (Selecting the Device)

```text
$ arecord -l
**** List of CAPTURE Hardware Devices ****
card 3: U0x46d0x825 [USB Device 0x46d:0x825], device 0: USB Audio [USB Audio]
```

- **`arecord -l`**: 시스템에 연결된 캡처(녹음) 하드웨어 카드 및 장치 번호 조회
- **전달인자 지정**: 위 출력 기준 카드 3, 장치 0이므로 **`plughw:3,0`** 전달

```bash
# Run visualizer and recorder specifying target capture device
./visualizer plughw:3,0
./wavrec plughw:3,0
```

- **기본값**: 전달인자 생략 시 소스 코드 기본값(`plughw:1,0`) 사용
- **식별자 변동**: USB 인식 순서에 따라 카드 번호가 변경될 수 있으므로 실행 전 확인 필수

---

## 실습 5 - 장치 설정 방법 (Two Ways to Configure)

- **하드웨어 매개변수**: 오디오 포맷, 채널 수, 표본화 주파수, 버퍼 크기 등 필수 설정값
- **하드웨어 협상**: 장치 미지원 매개변수는 지원 근사값으로 자동 보정되거나 설정 실패 반환

| 설정 함수 | 호출 방식 | 주요 적용 상황 |
| :--- | :--- | :--- |
| **`snd_pcm_set_params()`** | 단 1회 일괄 호출 | 기본 포맷 및 버퍼 사양만 빠르게 설정할 때 |
| **`snd_pcm_hw_params_*()`** | 세부 항목별 개별 호출 | 주기·버퍼를 정밀 제어하고 실측값을 확인할 때 |

- 고정 규격 녹음 환경이므로 본 실습에서는 단순화된 **`snd_pcm_set_params()`** 채택

---

## 실습 5 - 장치 설정 방법 (Two Ways to Configure) (Cont'd)

### `snd_pcm_set_params()` 매개변수 구조

| 매개변수 | 실습 설정값 | 기술적 의미 |
| :--- | :--- | :--- |
| **`format`** | `SND_PCM_FORMAT_S16_LE` | 16비트 부호 있는 정수(리틀 엔디언) |
| **`access`** | `SND_PCM_ACCESS_RW_INTERLEAVED` | 채널 인터리빙 방식 순차 읽기 접근 |
| **`channels`** | `1` | 단일 마이크 입력(모노) |
| **`rate`** | `16000` | 초당 표본화 주파수(16kHz) |
| **`soft_resample`** | `1` | 지원 불가 주파수의 소프트웨어 변환 허용 |
| **`latency`** | `100000` | 요구 지연 시간(100ms 버퍼링 기준) |

- **반환값 판정**: 성공 시 0 반환, 실패 시 음수 오류 코드 반환
- **오류 메시지**: `snd_strerror()`로 ALSA 오류 코드를 사람이 읽을 수 있는 문자열로 변환

---

## 실습 5 - 구성과 빌드 (Layout and Build)

```text
mep/
├── common/
│   └── signal_stop.hpp
└── lab05/src/
    ├── 00_audio_visualizer.cc
    └── 01_wav_record.cc
```

```bash
cd mep/lab05/src

# Compile visualizer and WAV recorder linking ALSA library
clang++ -std=c++14 -Wall -Wextra -I../../common \
        00_audio_visualizer.cc -o visualizer -lasound
clang++ -std=c++14 -Wall -Wextra -I../../common \
        01_wav_record.cc -o wavrec -lasound
```

- **`-lasound`**: ALSA 사용자 영역 공유 라이브러리 필수 링크
- **`-I../../common`**: 공용 헤더 `signal_stop.hpp`를 찾을 디렉터리 지정
- **공용 헤더의 전체 코드**: 9장 부록 참조

---

## 실습 5-A - 녹음 상수 (Capture Constants)

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --to 18"

- **`kRate`**: 16,000Hz 표본화로 8,000Hz 미만 성분까지 캡처
  - 나이퀴스트 정리: 표본화 주파수의 절반 미만 성분만 복원 가능
- **`kPeriod`**: 1,024프레임 단위 버퍼 처리(64ms 주기 갱신)
- **`kFloorDb`**: -60dBFS 이하 측정값은 주변 배경 잡음(무음)으로 간주

---

## 실습 5-A - 진폭 계산 (Amplitude)

- **단순 평균의 한계**: 0을 기준으로 진동하는 오디오 교류 파형은 양수·음수가 상쇄되어 0에 수렴
- **RMS(Root Mean Square)**: 표본 제곱의 평균에 제곱근을 취한 실효 신호 세기

$$\text{RMS} = \sqrt{\frac{1}{N}\sum_{i=1}^{N} x_i^2}$$

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --from 19 --to 27"

- **결과**: 제곱으로 부호를 없애 대칭 신호에서도 0이 아닌 세기를 얻음

---

## 실습 5-A - 데시벨 변환 (Decibels)

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --from 28 --to 35"

- **dBFS(Decibels Full Scale)**: 디지털 최대 진폭 32,768을 0dBFS로 두고 상대 음수로 표현
  - 수식: $\text{dBFS} = 20 \log_{10}(\text{RMS} / 32768)$
  - 예: RMS 328(최대의 1/100)은 -40dBFS

---

## 실습 5-A - 데시벨 변환 (Decibels) (Cont'd - 1)

- **청각 특성(베버-페히너 법칙)**: 소리 세기의 차이가 아닌 비율에 반응
  - 예: 조용한 방에서 들리는 바늘 소리가 공연장에서는 들리지 않음
  - 인지 기준: 현재 소리 대비 커진 비율(근사적 로그 반응)
  - 진폭 100→200(+100)과 1,000→2,000(+1,000)은 증가량이 10배 차이
  - 두 변화 모두 같은 2배 증가로 인지
- **넓은 범위 압축**: 선형으로 다루기 어려운 넓은 범위를 작은 수로 표현
  - 가청 범위: 가장 작은 소리와 고통을 주는 소리의 음압 차이 수백만 배
  - 16비트 진폭: 1 ~ 32,768(약 3만 배)을 약 -90 ~ 0dBFS로 표현

---

## 실습 5-A - 데시벨 변환 (Decibels) (Cont'd - 2)

- **비율의 덧셈화**: 진폭이 같은 비율로 변하면 dB 값은 같은 양만큼 변화
  - 수식: $\Delta\text{dB} = 20 \log_{10}(A_2 / A_1)$($A_1$: 변화 전, $A_2$: 변화 후 진폭)
  - 2배: $20 \log_{10} 2 \approx 20 \times 0.301 \approx +6\text{dB}$
  - 10배: $20 \log_{10} 10 = 20 \times 1 = +20\text{dB}$
  - 1/10배: $20 \log_{10} 0.1 = 20 \times (-1) = -20\text{dB}$
- **16비트 범위의 dBFS 값**: 최대 진폭 $32{,}768 = 2^{15}$ 기준
  - 최대 진폭(32,768): $20 \log_{10} 1 = 0\text{dBFS}$
  - 최소 진폭(1): $20 \log_{10} 2^{-15} = -20 \times 15 \times \log_{10} 2 \approx -90.3\text{dBFS}$

---

## 실습 5-A - 데시벨 변환 (Decibels) (Cont'd - 3)

- **데시벨의 기원**: 통신 선로의 전력 손실을 나타내던 단위 벨(Bel)의 1/10
  - 전력(Power): 단위 시간당 전달되는 에너지
  - 전력 비: $\text{dB} = 10 \log_{10}(P_2 / P_1)$
- **계수 20의 도출**: 전력은 진폭의 제곱에 비례($P \propto A^2$)
  - 전력 비 공식에 진폭 비 대입

$$\text{dB} = 10 \log_{10}\frac{A_2^2}{A_1^2} = 10 \log_{10}\left(\frac{A_2}{A_1}\right)^2 = 20 \log_{10}\frac{A_2}{A_1}$$

- **결론**: 로그 성질 $\log x^2 = 2 \log x$에 의해 진폭 비에는 $20 \log_{10}$ 적용

---

## 실습 5-A - 데시벨 변환 (Decibels) (Cont'd - 4)

| RMS | 최대 대비 | 선형 막대(50칸) | dBFS | dBFS 막대(50칸) |
| ---: | ---: | ---: | ---: | ---: |
| 32,768 | 1 | 50칸 | 0 | 50칸 |
| 3,277 | 1/10 | 5칸 | -20 | 33칸 |
| 328 | 1/100 | 0칸 | -40 | 16칸 |
| 33 | 1/1,000 | 0칸 | -59.9 | 0칸 |

- **선형 막대의 한계**: RMS 655(최대의 1/50) 이하는 모두 0칸
  - 귀로 구별되는 작은 소리 사이의 차이가 막대에 나타나지 않음
- **dBFS 막대**: 진폭 10배 차이마다 약 17칸씩 균등 배분
  - 막대 길이 변화가 청각이 느끼는 변화 크기에 근사적으로 비례
- **하한(`kFloorDb`)**: -60dBFS 미만은 -60으로 고정하여 무음 처리
  - RMS 0이면 $\log_{10} 0$이 정의되지 않으므로 하한 값을 직접 반환

---

## 실습 5-A - 장치 열기 (Opening the Device)

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --from 36 --to 54"

- **`SND_PCM_STREAM_CAPTURE`**: 녹음(캡처) 방향 스트림 열기(마지막 전달인자 0은 블로킹 모드)
- **블로킹 동작**: 요청한 프레임(1,024개)이 버퍼에 찰 때까지 호출 스레드 대기
- **오류 처리**: 장치 열기·매개변수 설정 실패 시 오류 원인 출력, 장치를 닫고 종료

---

## 실습 5-A - 오버런과 복구 (Overruns)

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --from 55 --to 65"

- **오버런 감지**: 버퍼 오버플로 발생 시 `snd_pcm_readi()`가 `-EPIPE` 반환
- **`snd_pcm_recover()`**: 스트림 오류를 복구하고 준비 상태로 되돌려 캡처 재개
- **내결함성 설계**: 순간적 지연에 의한 손실 발생 시 프로세스를 종료하지 않고 루프 유지

---

## 실습 5-A - 막대 출력 (Drawing the Bar)

[//]: # "INCLUDE: ./mep/14/src/00_audio_visualizer.cc --from 66"

- **막대 길이 매핑**: -60dBFS(0칸) ~ 0dBFS(50칸) 선형 보간
- **캐리지 리턴(`\r`)**: 줄바꿈 없이 커서를 라인 시작점으로 이동하여 동일 행 갱신
- **`std::fflush(stdout)`**: 개행 없는 출력은 줄 버퍼에 남으므로 강제로 비워 즉시 표시

---

## 실습 5-B - WAV 파일 구조 (WAV Container)

![h:400 center](img/02-wav-header.png)

- **RIFF(Resource Interchange File Format)**: 식별자, 크기, 데이터를 청크 단위로 구성
- **PCM WAV**: 44바이트 표준 헤더 뒤에 원시 PCM 표본 바이트열이 연속 배치
- **리틀 엔디언**: 다중 바이트 정수의 하위 바이트를 메모리 낮은 주소에 선행 배치
- **크기 지연 확정**: 전체 파일 크기 및 오디오 데이터 크기는 녹음 종료 시점에만 계산 가능

---

## 실습 5-B - WAV 파일 구조 (WAV Container) (Cont'd)

### 44바이트 헤더 구조 (44-Byte Header)

```text
offset size field            value in this lab
0      4    "RIFF"
4      4    RIFF size        36 + data size (patched at the end)
8      4    "WAVE"
12     4    "fmt "           chunk ID with a trailing space
16     4    fmt size         16
20     2    audio format     1 (PCM)
22     2    channels         1
24     4    sample rate      16000
28     4    byte rate        32000 (sample rate x block align)
32     2    block align      2 (channels x bits / 8)
34     2    bits per sample  16
36     4    "data"
40     4    data size        sample bytes (patched at the end)
44     ...  samples
```

- **RIFF 청크 크기**: 전체 파일 바이트 크기에서 `RIFF` 식별자 및 크기 필드(8바이트)를 제외한 값

---

## 실습 5-B - 녹음 상수 (Capture Constants)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --to 18"

- **`kChannels`, `kBits`**: WAV 헤더의 채널 수·비트 깊이 필드에 기록할 값
- **`kHeaderBytes`**: 44바이트 표준 헤더 오프셋 및 RIFF 크기 계산 기준
- **`kOutPath`**: 출력 파일명(`record.wav`) 지정

---

## 실습 5-B - 바이트 단위 기록 (Little Endian)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --from 19 --to 34"

- **엔디언 독립성**: 비트 연산(`value & 0xFF`)으로 최하위 바이트부터 기록하여 호스트 아키텍처 무관 보장
- **직접 메모리 덤프 지양**: 정수를 `std::fwrite()`로 그대로 쓰면 빅 엔디언 시스템에서 바이트 순서 역전
- **표본 데이터**: ALSA 드라이버가 `S16_LE` 포맷으로 제공하므로 원시 버퍼 그대로 기록

---

## 실습 5-B - 헤더 구성 (Header Layout)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --from 35 --to 47"

- **`align`**: 단일 프레임 크기(1채널 × 16비트 / 8 = 2바이트)
- **초당 전송량**: 16,000Hz × 2바이트 = 32,000바이트/초
- **단락 평가(`&&`)**: 앞 쓰기가 실패하면 뒤 쓰기를 실행하지 않고 `false` 반환

---

## 실습 5-B - 장치 및 파일 열기 (Opening Device and File)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --from 48 --to 66"

- **임시 헤더 선행 기록**: 크기 필드를 0으로 임시 설정한 44바이트 헤더를 파일 선두에 먼저 기록
- **표본 쓰기 오프셋**: 헤더 기록 후 파일 포인터가 44바이트 오프셋에 위치하여 표본 데이터 바로 연결
- **단계별 검증**: 장치 열기부터 헤더 기록까지 하나라도 실패하면 자원 정리 후 조기 반환

---

## 실습 5-B - 녹음 루프 (Recording Loop)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --from 67 --to 84"

- **프레임 누적**: 읽은 프레임 수 × 2바이트 단위로 파일에 누적 기록
- **진행 시간 표시**: 터미널 동일 행에 녹음 시간을 실시간 갱신
- **디스크 오류 검출**: 파일 쓰기 바이트 불일치 시 루프 즉시 탈출

---

## 실습 5-B - 크기 필드 되메우기 (Patching the Sizes)

[//]: # "INCLUDE: ./mep/14/src/01_wav_record.cc --from 85"

- **헤더 갱신**: Ctrl-C(SIGINT)로 루프 종료 후 `std::fseek()`으로 파일 맨 앞에서 실측 크기 기록
- **미갱신 시 문제**: 크기 필드가 0인 채로 남으면 미디어 플레이어가 0초 음원으로 잘못 인식
- **강제 종료 한계**: `kill -9` 수신 시 마감 로직이 우회되므로 헤더가 갱신되지 않음

---

## 실습 5 - 확인 방법 (Checking It Works)

```bash
# 1. Identify recording device card and device index
arecord -l

# 2. Run audio visualizer to observe decibel level meter
./visualizer plughw:3,0

# 3. Record audio to WAV file and terminate with Ctrl-C
./wavrec plughw:3,0

# 4. Play back the recorded audio file
aplay record.wav
```

| 증상 | 발생 원인 | 조치 방안 |
| :--- | :--- | :--- |
| **장치 열기 실패** | 카드/장치 번호 불일치 | `arecord -l` 확인 후 식별자 명시 |
| **막대 반응 없음** | 캡처 볼륨 음소거 | `alsamixer`에서 캡처 볼륨 상향 |
| **재생 시간 0초** | WAV 헤더 크기 미갱신 | Ctrl-C 정상 시그널로 종료 여부 확인 |

---

## 실습 5 - 과제 (Tasks)

1. **비주얼라이저 측정**: 정숙 상태와 발화 상태의 dBFS 수치 측정 및 비교
2. **표본화 주파수 실험**: 8,000Hz 및 44,100Hz 녹음 시 파일 크기 증가 비율 비교
3. **WAV 헤더 변조**: 표본 변환 없이 헤더의 표본화 주파수만 32kHz·8kHz로 변경 후 재생 속도·음높이 변화 관찰
4. **정량적 파일 크기 검증**: 5초 녹음 파일 크기와 이론값(`16000 × 2 × 5 + 44 = 160044`바이트) 대조
5. **오버런 유발 실험**: Ctrl-Z 일시 정지 후 `fg` 재개로 인위적 오버런 유발 및 복구 로직 관찰

### 고찰 항목

- **진폭 산출 방식**: 단순 산술 평균 대신 RMS를 사용하는 음향학적 이유 분석
- **오버런 처리**: 드라이버 버퍼 오버런 발생 시 프로세스 종료 대신 복구해야 하는 이유
- **스트리밍 컨테이너**: 크기 필드를 사전 예측할 수 없는 헤더 구조의 장단점 및 대안 분석

---

## 참고 자료 (References)

- **ALSA PCM Interface (alsa-lib)**: [https://www.alsa-project.org/alsa-doc/alsa-lib/group___p_c_m.html](https://www.alsa-project.org/alsa-doc/alsa-lib/group___p_c_m.html)
