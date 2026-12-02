<!-- _class: lead -->

# 마이크로임베디드프로그래밍

## 실습 6 - 사진과 영상 촬영

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 실습 6 - 목표 (Goals)

- **프레임 수신**: V4L2(Video4Linux2) 스트리밍 I/O로 USB 웹캠의 영상 프레임을 연속 수신
- **사진 저장**: MJPEG(Motion JPEG) 프레임 1장을 변환 없이 JPEG(Joint Photographic Experts Group) 파일로 저장
- **영상 녹화**: 연속 프레임을 이어 붙여 AVI(Audio Video Interleave) 파일로 기록

| 프로그램              | 내용                              |
| --------------------- | --------------------------------- |
| `00_photo_capture.cc` | 온전한 프레임 1장을 사진으로 저장 |
| `01_video_record.cc`  | 연속 프레임을 AVI 파일로 기록     |

- **사용 API**: OpenCV 같은 영상 라이브러리 없이 V4L2의 `ioctl()` 요청을 직접 호출
- **공용 헤더**: Ctrl-C 처리용 `signal_stop.hpp`만 사용(전체 코드는 9장 부록 참조)

---

## 실습 6 - 오디오 입력과의 차이 (What Changes)

| 구분      | 오디오(실습 5)                          | 영상(실습 6)                    |
| --------- | --------------------------------------- | ------------------------------- |
| 데이터 양 | 초당 32000바이트                        | 640×480 MJPEG 기준 초당 약 1MB  |
| 전달 방식 | 드라이버 버퍼에서 프로그램으로 **복사** | 드라이버 버퍼를 **매핑해 공유** |
| 압축      | 사용하지 않음                           | 카메라가 MJPEG으로 압축해 전송  |
| 실패 양상 | 표본 손실(오버런)                       | 프레임이 **잘린 채** 도착       |

- **오디오 RW**: `snd_pcm_readi()`로 ALSA 데이터를 별도 `samples` 배열에 복사
- **복사 비용**: 데이터 복사에 CPU 시간과 메모리 대역폭 사용
- **영상 MMAP**: 드라이버 버퍼를 `mmap()`으로 프로그램 주소 공간에 연결해 직접 읽음

---

## 실습 6 - V4L2란 (Video4Linux2)

- **V4L2**: 웹캠·캡처 보드 등을 다루는 Linux 커널의 표준 영상 입출력 인터페이스
- **장치 파일**: 카메라는 `/dev/video0` 같은 문자 디바이스로 노출
- **`ioctl()`**: 장치 파일에 요청 코드와 구조체를 전달해 장치별 동작을 수행하는 시스템 콜
- **제어 방법**: `open()`으로 장치를 연 뒤 형식 설정과 버퍼 교환을 모두 `ioctl()` 요청으로 수행

| `ioctl()` 요청     | 동작                                           |
| ------------------ | ---------------------------------------------- |
| `VIDIOC_S_FMT`     | 해상도와 픽셀 형식을 요청하고 실제 적용값 수신 |
| `VIDIOC_REQBUFS`   | 드라이버에 버퍼 할당 요청                      |
| `VIDIOC_QUERYBUF`  | 버퍼의 길이와 매핑용 오프셋 조회               |
| `VIDIOC_QBUF`      | 빈 버퍼를 드라이버의 입력 큐에 넣음            |
| `VIDIOC_DQBUF`     | 채워진 버퍼를 출력 큐에서 꺼냄                 |
| `VIDIOC_STREAMON`  | 캡처 시작                                      |
| `VIDIOC_STREAMOFF` | 캡처 중지                                      |

---

## 실습 6 - 버퍼 주고받기 (Streaming I/O)

```text
program                          driver
   |  QBUF (empty buffer #0)  ->    |
   |  QBUF (empty buffer #1)  ->    |
   |  STREAMON                ->    |   capture starts
   |                                |   fills #0 with frame A
   |  <- DQBUF (full buffer #0)     |
   |  ... process frame A ...       |   can fill #1 with frame B
   |  QBUF (buffer #0 again)  ->    |
   |  <- DQBUF (full buffer #1)     |
```

- **#0과 #1**: 같은 용도의 별도 버퍼, 한쪽을 처리하는 동안 다른 쪽을 채울 수 있음
- **QBUF(queue buffer)**: 드라이버가 채울 버퍼를 큐에 넣음(사진 촬영 요청이 아님)
- **DQBUF(dequeue buffer)**: 완료된 버퍼의 인덱스와 데이터 길이를 반환(그림의 순서는 예시)
- **반환 누락 시**: 입력 큐에 빈 버퍼가 남지 않아 다음 `DQBUF`가 반환되지 않고 대기
- **유효 기간**: `DQBUF`로 꺼낸 버퍼의 내용은 다시 `QBUF` 하기 전까지만 유효

---

## 실습 6 - 왜 MJPEG인가 (Why MJPEG)

| 형식  | 640×480 프레임 1장           | 30fps 대역폭 |
| ----- | ---------------------------- | ------------ |
| YUYV  | 614400바이트(약 600KB)       | 약 18.4MB/s  |
| MJPEG | 약 20~40KB(장면에 따라 다름) | 약 1MB/s     |

- **fps**(frames per second): 초당 프레임 수
- **YUYV**: 픽셀 2개를 4바이트(밝기 Y 2개, 색차 U·V 각 1개)로 표현하는 비압축 형식, 픽셀당 2바이트
- **MJPEG**: 프레임마다 독립된 JPEG 이미지로 압축하는 형식
- **사진 저장**: MJPEG 프레임 1장이 곧 JPEG 이미지이므로 인코딩 없이 바이트 복사로 저장

---

## 실습 6 - 왜 MJPEG인가 (Why MJPEG) (Cont'd)

- **YUYV**: 밝기 Y와 색차 U·V의 바이트 순서 `Y0 U0 Y1 V0`를 나타내는 형식 이름
- **YUYV 장단점**: JPEG 압축 손실·디코딩은 없지만, 비압축 데이터의 전송량이 큼
- **MJPEG**(Motion JPEG): 각 프레임을 독립된 JPEG 이미지로 압축하는 영상 형식
- **MJPEG 장단점**: 전송량은 작지만, JPEG 손실 압축이며 픽셀 처리 시 디코딩이 필요
- **실습 선택 이유**: USB 대역폭 절약과 재인코딩 없는 JPEG 사진·AVI 영상 저장

### USB 대역폭 (USB Bandwidth)

- **등시성(isochronous) 전송**: 일정 대역폭을 예약해 웹캠 영상 등을 주기적으로 전송
- **엔드포인트(endpoint)**: USB 장치 내부에서 한 종류의 데이터를 주고받는 통로
- **USB 2.0 상한**: 등시성 엔드포인트 1개의 최대치는 1024바이트 × 3회 × 8000회/s = 약 24.6MB/s
- **YUYV 640×480 30fps**: 약 18.4MB/s로 상한의 약 75%를 차지
- **YUYV 1280×720 30fps**: 1280 × 720 × 2 × 30 = 약 55.3MB/s로 상한을 초과
- **MJPEG**: 640×480 30fps 기준 약 1MB/s로 YUYV의 약 18분의 1

---

## 실습 6 - 구성과 빌드 (Layout and Build)

```text
mep/
├── common/
│   └── signal_stop.hpp
└── lab06/src/
    ├── 00_photo_capture.cc
    └── 01_video_record.cc
```

```bash
cd mep/lab06/src
clang++ -std=c++14 -Wall -Wextra -I../../common 00_photo_capture.cc -o photo
clang++ -std=c++14 -Wall -Wextra -I../../common 01_video_record.cc -o videorec
```

- **링크 라이브러리 없음**: V4L2는 커널 인터페이스이고 `ioctl()`은 C 라이브러리에 포함되므로 `-l` 옵션 불필요
- **`v4l2-ctl --list-devices`**: 연결된 영상 장치와 `/dev/videoN` 경로를 나열(`v4l-utils` 패키지)
- **`v4l2-ctl -d /dev/video0 --list-formats-ext`**: 지원하는 픽셀 형식별 해상도와 프레임률을 나열

---

## 실습 6-A - 전체 흐름 (Program Flow)

```text
main()
  open -> SetFormat -> MapBuffers -> STREAMON
  warm-up : Grab -> Requeue            (repeat until Ctrl-C)
  shot    : Grab -> IsCompleteJpeg     (up to 15 tries)
  save    : fwrite -> STREAMOFF -> munmap -> close
```

- **준비 단계**: 형식 협상, 버퍼 요청·매핑, 캡처 시작을 순서대로 수행
- **워밍업 단계**: Ctrl-C를 누를 때까지 프레임을 받아 바로 반환
- **셔터 단계**: SOI·EOI를 모두 갖춘 프레임이 올 때까지 다시 받음
- **6-B와의 관계**: 준비 단계와 `Grab()`·`Requeue()`는 6-B 녹화 프로그램에서도 그대로 사용

---

## 실습 6-A - 헤더 (Headers)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --to 11"

- **`<linux/videodev2.h>`**: V4L2의 구조체(`v4l2_format`, `v4l2_buffer` 등), 요청 코드, 형식 상수 정의
- **`<sys/ioctl.h>`**: `ioctl()` 선언
- **`<sys/mman.h>`**: `mmap()`·`munmap()` 선언
- **`<fcntl.h>`·`<unistd.h>`**: `open()`·`close()` 선언

---

## 실습 6-A - 촬영 상수 (Capture Constants)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 12 --to 22"

- **`kBufferCount`**: 드라이버에 요청할 버퍼 수
- **`kMaxAttempts`**: 셔터 단계에서 온전한 프레임을 찾을 최대 시도 횟수
- **`g_buffers`, `g_lengths`**: 매핑한 버퍼의 주소와 길이, 종료 시 `munmap()`에 필요하므로 익명 네임스페이스에 보관

---

## 실습 6-A - 형식 협상 (Negotiating the Format)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 23 --to 36"

- **`VIDIOC_S_FMT`**: 요청을 드라이버에 전달하면 드라이버가 실제 적용값으로 구조체를 수정
- **결과 확인**: 카메라가 MJPEG을 지원하지 않으면 다른 형식으로 바뀌므로 `pixelformat`을 다시 비교
- **`V4L2_FIELD_ANY`**: 비월 주사(한 프레임을 홀수 줄과 짝수 줄로 나눠 전송) 여부를 드라이버에 맡김
- **한계**: 해상도도 바뀔 수 있으나 이 코드는 `pixelformat`만 확인

---

## 실습 6-A - 버퍼 요청 (Requesting Buffers)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 37 --to 47"

- **`V4L2_MEMORY_MMAP`**: 드라이버가 할당한 메모리를 프로그램이 매핑해 쓰는 방식
- **개수 확인**: 드라이버는 요청보다 적거나 많은 버퍼를 할당할 수 있음
  - 2개 미만: 프로그램이 버퍼를 읽는 동안 드라이버가 채울 버퍼가 없음
  - 4개 초과: `g_buffers` 배열의 범위를 벗어나므로 실패 처리

---

## 실습 6-A - 버퍼 매핑 (Mapping the Buffers)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 48 --to 63"

- **`VIDIOC_QUERYBUF`**: 버퍼 `i`의 길이(`length`)와 매핑용 오프셋(`m.offset`) 조회
- **`MAP_SHARED`**: 드라이버가 버퍼에 쓴 내용이 매핑한 주소에서 그대로 보임
- **`VIDIOC_QBUF`**: 매핑한 빈 버퍼를 입력 큐에 넣어 드라이버가 채울 수 있게 함

---

## 실습 6-A - 프레임 받기 (Grabbing a Frame)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 64 --to 74"

- **`VIDIOC_DQBUF`**: 프레임이 채워진 버퍼 1개를 꺼내 인덱스와 길이를 반환
  - `O_NONBLOCK` 없이 연 장치이므로 완료된 버퍼가 없으면 호출 스레드가 대기
  - 완료된 버퍼가 있으면 즉시 반환하며, 신호나 오류로 대기가 중단될 수도 있음
- **`bytesused`**: 실제 프레임 데이터의 길이, 버퍼 전체 크기(`length`)와 다름
- **`Grab()` 반환값**: 꺼낸 버퍼의 번호(`index`), 실패하면 -1
- **한계**: 드라이버가 전송 오류를 감지한 버퍼에는 `V4L2_BUF_FLAG_ERROR`가 설정되지만, 이 코드는 확인하지 않음

---

## 실습 6-A - 버퍼 반환 (Requeueing a Buffer)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 75 --to 84"

- **`Requeue()`**: 다 쓴 버퍼를 `VIDIOC_QBUF`로 입력 큐에 다시 넣음
- **반환하지 않으면**: 할당된 버퍼를 모두 꺼낸 뒤 다음 `VIDIOC_DQBUF`가 대기

---

## 실습 6-A - 프레임 검증 (Validating the Frame)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 85 --to 93"

- **JPEG 표식**: JPEG 파일은 `FF D8`(SOI, Start of Image)로 시작해 `FF D9`(EOI, End of Image)로 끝남
- **잘린 프레임**: USB 전송 오류로 프레임이 끊겨도 드라이버는 `bytesused > 0`인 버퍼를 전달할 수 있음
- **검증하지 않으면**: 끝부분이 없는 JPEG 파일이 저장되어 뷰어에 따라 열리지 않거나 아래쪽이 깨져 보임
- **한계**: 일부 카메라는 허프만 테이블(DHT, Define Huffman Table)을 생략한 MJPEG 프레임을 보냄
  - 표준 기본 테이블을 적용하지 않는 디코더에서는 SOI·EOI가 온전해도 열리지 않을 수 있음

---

## 실습 6-A - 캡처 시작 (Starting the Capture)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 94 --to 104"

- **시작 순서**: 장치 열기 → 신호 처리기 설치 → 형식 설정 → 버퍼 매핑 → `VIDIOC_STREAMON`
- **`VIDIOC_STREAMON`**: 입력 큐의 버퍼에 프레임을 채우기 시작하도록 캡처를 시작
- **실패 시**: 웹캠 연결 여부를 확인하도록 안내하고 종료

---

## 실습 6-A - 워밍업 (Warming Up)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 105 --to 117"

- **코드 동작**: Ctrl-C까지 `Grab()`과 `Requeue()`를 반복하며 받은 프레임을 저장하지 않고 버림
- **버리는 이유**: 카메라 내장 기능인 자동 노출·화이트 밸런스가 안정될 때까지 1~2초 필요
- **자동 노출(auto exposure)**: 장면 밝기에 맞춰 센서의 노출 시간을 조절하는 내장 기능
- **화이트 밸런스(white balance)**: 조명 색과 무관하게 흰 물체가 흰색으로 찍히도록 색 비율을 보정하는 내장 기능
- **`seen`**: 버린 프레임 수, 저장 성공 메시지에 출력
- **워밍업이 없으면**: 첫 프레임이 어둡거나 색이 틀어질 수 있음(과제 2에서 비교)

---

## 실습 6-A - 셔터 (Taking the Shot)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 118 --to 132"

- **재시도**: SOI와 EOI를 모두 갖춘 프레임이 올 때까지 최대 15프레임 시도
- **불합격 버퍼 반환**: 할당된 버퍼를 모두 꺼내면 다음 `VIDIOC_DQBUF`가 대기
- **합격 버퍼**: 저장이 끝날 때까지 반환하지 않으므로 드라이버가 내용을 덮어쓰지 않음

---

## 실습 6-A - 저장 (Saving the Photo)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 133 --to 145"

- **바이트 복사**: MJPEG 프레임은 그 자체가 JPEG 이미지이므로 `fwrite()` 한 번으로 저장
- **저장 길이**: 버퍼 전체(`length`)가 아니라 실제 데이터 길이(`bytesused`)만큼 기록
- **실패 시**: 15프레임 안에 온전한 프레임이 없으면 USB 연결 점검을 안내하고 종료 코드 1 반환

---

## 실습 6-A - 정리 (Cleanup)

[//]: # "INCLUDE: ./mep/15/src/00_photo_capture.cc --from 146"

- **정리 순서**: `VIDIOC_STREAMOFF`로 캡처를 멈춘 뒤 `munmap()`, `close()` 순서로 자원 해제
- **`nullptr` 확인**: 매핑하지 않은 버퍼는 초깃값 `nullptr`로 남아 있으므로 `munmap()` 대상에서 제외

---

## 실습 6-B - 전체 흐름 (Program Flow)

```text
main()
  open -> SetFormat -> MapBuffers -> STREAMON      (same as 6-A)
  avi.WriteHeader()                                sizes left as 0
  loop until Ctrl-C:
    Grab -> avi.WriteFrame -> Requeue
  STREAMOFF -> avi.Finalise()                      index + size patching
  munmap -> close
```

- **공통 부분**: 형식 협상, 버퍼 매핑, `Grab()`·`Requeue()`는 6-A와 같으므로 생략
- **AVI 기록 객체**(`avi`): 헤더 작성, 프레임 기록, 마감을 담당
- **코드 게재**: 6-A와 겹치는 부분을 제외한 나머지 코드를 이후 슬라이드에서 차례로 설명

---

## 실습 6-B - MJPEG과 AVI (Video Format and Container)

- **MJPEG**: 각 프레임을 JPEG로 압축하는 영상 형식
- **AVI**: 영상 프레임과 프레임률·해상도·인덱스 등을 묶는 컨테이너
- **원시 저장의 한계**: JPEG를 이어 붙인 `.mjpeg` 파일에는 프레임률 정보가 없음
  - 재생 프로그램이 속도를 추정하므로 재생 시간이 실제 녹화 시간과 달라질 수 있음
  - 인덱스가 없어 원하는 위치로 이동하려면 파일 전체를 읽어야 함
- **AVI 선택 이유**: 측정한 프레임률과 인덱스를 함께 기록해 정확한 재생·탐색 보장
- **이 실습**: MJPEG 프레임을 재인코딩하지 않고 그대로 AVI에 저장

---

## 실습 6-B - AVI 컨테이너 (AVI Container)

![h:160 center](img/00-avi-header.png)

- **RIFF**(Resource Interchange File Format): 4바이트 태그·4바이트 크기·데이터로 이루어진 청크를 이어 붙이는 파일 형식
- **AVI**: RIFF 형식의 영상 파일, 실습 5의 WAV보다 청크가 한 단계 더 중첩
- **LIST 청크**: 다른 청크를 담는 청크이며, 크기 뒤에 4바이트 목록 이름(`hdrl`, `movi` 등)이 옴

---

## 실습 6-B - AVI 컨테이너 (AVI Container) (Cont'd - 1)

```text
RIFF "AVI "
├── LIST "hdrl"        headers
│   ├── "avih"         main header: us per frame, frame count, size
│   └── LIST "strl"    one stream
│       ├── "strh"     stream header: MJPG, frame rate, length
│       └── "strf"     stream format: width, height, compression
├── LIST "movi"        the frames themselves
│   └── "00dc" ...     one chunk per frame
└── "idx1"             index: offset and size of every frame
```

- **`00dc`**: 스트림 0번의 압축 영상(compressed video) 프레임을 담는 청크
- **크기 필드 문제**: 크기와 프레임 수는 녹화가 끝나야 알 수 있으므로 0으로 기록한 뒤 마지막에 되메움
- **한계**: 크기 필드가 32비트이므로 수 GB 이상의 긴 녹화에는 OpenDML(AVI 2.0) 확장이 필요

---

## 실습 6-B - AVI 컨테이너 (AVI Container) (Cont'd - 2)

### 주 헤더 구조 (Main Header)

```text
offset size field            value in this lab
0      4    "RIFF"
4      4    RIFF size        file size - 8 (patched at the end)
8      4    "AVI "
12     12   LIST "hdrl"      size 192
24     8    "avih"           size 56
32     4    us per frame     33333 -> measured (patched)
36     4    max bytes/sec    0 (patched)
40     4    padding unit     0
44     4    flags            0x10 (AVIF_HASINDEX)
48     4    total frames     0 -> measured (patched)
52     4    initial frames   0
56     4    streams          1
60     4    suggested buffer 0 -> largest frame (patched)
64     4    width            640
68     4    height           480
72     16   reserved         0
```

- **`avih_pos_`**: 오프셋 32로, `avih` 본문 되메우기의 기준 위치

---

## 실습 6-B - AVI 컨테이너 (AVI Container) (Cont'd - 3)

### 스트림 헤더 구조 (Stream Header)

```text
offset size field              value in this lab
88     12   LIST "strl"        size 116
100    8    "strh"             size 56
108    4    stream type        "vids"
112    4    codec              "MJPG"
116    4    flags              0
120    4    priority, language 0, 0
124    4    initial frames     0
128    4    scale              1
132    4    rate               30 -> measured (patched)
136    4    start              0
140    4    length in frames   0 -> measured (patched)
144    4    suggested buffer   0 -> largest frame (patched)
148    4    quality            0xFFFFFFFF (default)
152    4    sample size        0 (variable)
156    8    frame rectangle    0, 0, 640, 480
```

- **`strh_pos_`**: 오프셋 108로, 프레임률(+24)·프레임 수(+32)·버퍼(+36) 되메우기의 기준
- **프레임 사각형**: 표시 영역의 좌표 2개와 폭·높이를 2바이트씩 기록

---

## 실습 6-B - AVI 컨테이너 (AVI Container) (Cont'd - 4)

### 스트림 형식과 프레임 목록 (Stream Format and Frames)

```text
offset size field            value in this lab
164    8    "strf"           size 40
172    4    header size      40
176    4    width            640
180    4    height           480
184    4    planes, bits     1, 24
188    4    compression      "MJPG"
192    4    size image       921600 (640 x 480 x 3)
196    16   reserved         0
212    12   LIST "movi"      size patched at the end
224    ...  "00dc" frames, then "idx1" index
```

- **오프셋 220**: LIST 청크는 태그(4)·크기(4)·목록 이름(4) 순서이므로 목록 이름 `movi`는 212+8에 위치
- **인덱스 기준**: `idx1`의 위치 값은 목록 이름 `movi`(오프셋 220) 기준 상대 오프셋(첫 프레임은 4)
- **`movi_start_`**: 오프셋 224로, 첫 프레임 청크가 시작되는 위치
- **`idx1` 길이**: 항목은 16바이트 고정, 전체 크기는 프레임 수 × 16으로 가변
- **`idx1` 이름**: 고정된 청크 이름
  - OpenDML(AVI 2.0)은 `indx`(상위 인덱스)와 `ix00` 같은 스트림별 인덱스 청크로 확장

---

## 실습 6-B - 녹화 상수와 시계 (Constants and Clock)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 16 --to 31 --no-comment"

- **추가 헤더**: `<cstdint>`·`<ctime>`·`<vector>`를 추가하고 나머지는 6-A와 동일
- **`kOutPath`**: 녹화 결과를 저장할 AVI 파일 이름
- **`kNominalFps`**: 실제 프레임률을 측정하기 전까지 헤더에 임시로 기록하는 값
- **`NowMillis()`**: `CLOCK_MONOTONIC`으로 현재 시각을 ms 단위로 반환
- **`CLOCK_MONOTONIC`**: 시스템 시각을 바꿔도 거꾸로 가지 않아 경과 시간 측정에 적합

---

## 실습 6-B - AVI 기록 클래스 (The AviWriter Class)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 97 --to 110 --no-comment"

- **역할**: 파일 소유와 헤더·프레임·인덱스 기록을 하나의 클래스로 묶음
- **생성자와 소멸자**: 생성 시 파일을 열고(`ok()`로 확인), 소멸 시 파일을 닫음
- **복사 금지**: 파일 핸들의 이중 닫힘을 막기 위해 복사 생성자·복사 대입을 `delete`
- **`frames()`**: 지금까지 기록한 프레임 수 반환

---

## 실습 6-B - 기록 도우미 (Write Helpers)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 241 --to 256 --no-comment"

- **`Tag()`**: 4글자 태그를 그대로 4바이트로 기록
- **`U32()`·`U16()`**: 최하위 바이트부터 기록해 리틀 엔디언 보장(실습 5의 WAV와 같은 이유)

---

## 실습 6-B - 되메우기와 멤버 변수 (Patching and Members)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 260 --to 274 --no-comment"

- **`Patch()`**: 저장해 둔 위치로 `fseek()` 후 0으로 남긴 필드를 덮어씀
- **`*_pos_`**: 마감 때 되메울 크기·헤더 필드의 파일 위치
- **`index_`·`sizes_`**: `idx1` 인덱스에 기록할 프레임 위치와 크기 목록
- **`max_frame_`**: 가장 큰 프레임 크기, 권장 버퍼 크기 필드에 기록

---

## 실습 6-B - 헤더 작성 (Writing the Header)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 114 --to 126 --no-comment"

- **`ftell()`**: 현재 파일 위치를 반환하며, 나중에 되메울 크기 필드의 위치를 저장하는 데 사용
- **`riff_size_pos_`, `avih_pos_`**: RIFF 크기 필드와 `avih` 본문의 시작 위치
- **`hdrl` 크기**: 하위 청크의 크기가 고정이므로 4 + 8 + 56 + 4 + 8 + 8 + 56 + 8 + 40 = 192바이트를 미리 기록

---

## 실습 6-B - 헤더 작성 (Writing the Header) (Cont'd - 1)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 129 --to 142 --no-comment"

- **`avih` 본문**: 프레임 간격(µs)부터 해상도까지 56바이트 고정 구조
- **`AVIF_HASINDEX`**: 파일 끝에 `idx1` 인덱스가 있음을 알리는 플래그
- **되메울 필드**: 최대 전송률·총 프레임 수·권장 버퍼 크기는 0으로 기록
- **`frame_delay`**: `kNominalFps` 기준 임시값, 마감 때 측정값으로 교체

---

## 실습 6-B - 헤더 작성 (Writing the Header) (Cont'd - 2)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 146 --to 163 --no-comment"

- **`vids`·`MJPG`**: 스트림 종류(영상)와 코덱(MJPEG)을 나타내는 4바이트 태그
- **`scale`·`rate`**: 프레임률을 rate ÷ scale로 표현, 마감 때 측정값으로 되메움
- **`strh_pos_`**: 되메울 프레임률·프레임 수 필드의 기준 위치

---

## 실습 6-B - 헤더 작성 (Writing the Header) (Cont'd - 3)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 167 --to 179 --no-comment"

- **`strf` 본문**: 비트맵 정보 형식으로 해상도·비트 수(24)·압축 태그(`MJPG`)를 기록
- **`width * height * 3`**: 비압축 기준의 프레임 크기 상한을 참고용으로 기록
- **`movi` LIST**: 프레임 청크가 들어갈 목록, 크기는 0으로 두고 마감 때 되메움
- **`movi_start_`**: 인덱스 위치 계산의 기준이 되는 `movi` 태그 직후 위치

---

## 실습 6-B - 프레임 기록 (Writing Frames)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 183 --to 201 --no-comment"

- **청크 구성**: `00dc` 태그, 4바이트 크기, JPEG 데이터 순서로 기록
- **패딩**: 홀수 길이 프레임 뒤에 1바이트를 추가하며, 청크 크기에는 포함하지 않음

---

## 실습 6-B - 인덱스와 되메우기 (Index and Patching)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 205 --to 217 --no-comment"

- **인덱스 정보**: `WriteFrame()`이 `index_`, `sizes_`에 모아 둔 프레임 위치(`movi` 태그 기준)와 크기
- **`idx1` 항목**: 프레임마다 태그, 플래그, 위치, 크기의 4개 필드(16바이트)를 기록
- **`AVIIF_KEYFRAME`**: 다른 프레임 없이 단독으로 디코딩할 수 있는 프레임임을 나타내는 플래그
  - MJPEG은 모든 프레임이 독립된 JPEG이므로 모든 항목에 설정
- **인덱스의 역할**: 재생 프로그램이 파일 전체를 읽지 않고 원하는 프레임 위치로 바로 이동

---

## 실습 6-B - 프레임률은 측정값 (Measured, Not Assumed)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 221 --to 237 --no-comment"

- **측정 프레임률**: 녹화한 프레임 수 ÷ 실제 녹화 시간
- **예**: 10초 동안 240프레임(24fps)을 받고 파일에 30fps로 기록하면 8초 만에 재생이 끝남
- **`avih` 되메우기**: 프레임 간격(μs), 총 프레임 수, 권장 버퍼 크기(최대 프레임 크기)
- **`strh` 되메우기**: 프레임률(+24), 프레임 수(+32), 권장 버퍼 크기(+36)

---

## 실습 6-B - 녹화 시작 (Starting the Recording)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 278 --to 292 --no-comment"

- **6-A와의 차이**: `AviWriter` 생성과 `WriteHeader()` 호출이 시작 조건에 추가
- **시작 실패**: 장치·형식·버퍼·헤더 기록 중 하나라도 실패하면 안내 후 종료
- **`fflush(stdout)`**: 줄바꿈 없는 진행 출력 전에 안내 메시지를 즉시 표시

---

## 실습 6-B - 녹화 루프 (Recording Loop)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 296 --to 309 --no-comment"

- **루프 순서**: `Grab()`으로 프레임을 꺼냄 → `WriteFrame()`으로 기록 → `Requeue()`로 버퍼 반환
- **진행 출력**: 15프레임마다 누적 프레임 수와 경과 시간을 같은 줄에 갱신

---

## 실습 6-B - 마감 (Finalising)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 313 --to 326 --no-comment"

- **녹화 시간**: 루프를 빠져나온 시점까지의 경과 시간을 `Finalise()`에 전달해 프레임률 계산
- **마감 순서**: `VIDIOC_STREAMOFF` → 인덱스 기록과 크기 되메우기 → `munmap()`, `close()`
- **마감 누락 시**: `kill -9`처럼 신호 처리기를 거치지 않고 종료하면 인덱스가 없고 크기 필드가 0인 파일이 남음

---

## 실습 6-B - 종료 출력 (Final Summary)

[//]: # "INCLUDE: ./mep/15/src/01_video_record.cc --from 329 --to 334 --no-comment"

- **요약 출력**: 파일 이름, 프레임 수, 녹화 시간, 측정 fps를 출력
- **측정 fps**: 프레임 수 ÷ 녹화 시간으로, 과제 3에서 `ffprobe` 결과와 비교

---

## 실습 6 - 확인 방법 (Checking It Works)

```bash
v4l2-ctl --list-devices                      # expect /dev/video0
v4l2-ctl -d /dev/video0 --list-formats-ext   # confirm MJPG is offered

./photo                      # Ctrl-C takes the picture
file photo.jpg               # expect "JPEG image data"

./videorec                   # Ctrl-C finalises the recording
ffplay record.avi
```

| 증상               | 원인                              | 조치                                     |
| ------------------ | --------------------------------- | ---------------------------------------- |
| 장치 열기 실패     | 권한 부족 또는 미연결             | `video` 그룹 가입, USB 연결 확인         |
| 형식 설정 실패     | 메타데이터 장치 노드를 연 경우    | `--all`로 영상 캡처 장치 확인            |
| MJPEG 거부         | 카메라가 지원하지 않음            | `--list-formats-ext`로 형식 확인         |
| 사진이 열리지 않음 | 잘린 프레임 저장                  | SOI·EOI 검증 동작 확인                   |

---

## 실습 6 - 과제 (Tasks)

1. 사진을 촬영하고 `file photo.jpg`로 JPEG 형식인지 확인
2. 자동 노출·화이트 밸런스가 켜져 있는지 확인하고 같은 구도·조명에서 두 사진 비교
   - 촬영 안내 직후 Ctrl-C를 누른 사진과 3초 이상 기다린 사진의 색·밝기를 기록
   - 차이가 작거나 없어도 기록
3. 약 10초 녹화 후 프레임 수·녹화 시간·fps를 기록하고 `ffprobe record.avi`와 비교
   - AVI 헤더의 fps는 정수로 반올림되므로 소수점까지 일치할 필요 없음
4. `--list-formats-ext`로 1280×720 MJPEG 지원을 확인
   - 두 코드의 `kWidth`·`kHeight`를 바꿔 빌드하고 `ffprobe photo.jpg`로 해상도 확인
   - JPEG 용량과 녹화 fps를 640×480과 비교(fps 감소는 필수가 아님)
5. 수 초 이상 녹화한 뒤 다른 터미널에서 PID(Process ID)를 확인해 `kill -9 PID`로 종료
   - 강제 종료본을 정상 종료본과 별도로 보관하고 `ffprobe`·재생·탐색 결과를 비교
   - 플레이어에 따라 강제 종료본도 복구 재생될 수 있음
6. `v4l2-ctl -d /dev/video0 --list-ctrls`로 채도(`saturation`)의 범위와 기존 값을 확인
   - `VIDIOC_STREAMON` 전에 `VIDIOC_S_CTRL`로 `V4L2_CID_SATURATION`을 최솟값으로 설정해 촬영
   - 원본과 설정 후 사진을 별도로 저장해 색상을 비교(완전한 흑백 여부는 카메라마다 다름)
   - 실습 후 `v4l2-ctl -d /dev/video0 --set-ctrl=saturation=<기존 값>`으로 복원

---

## 실습 6 - 고찰 (Discussion)

- 버퍼를 복사하지 않고 매핑해 쓰는 이유는 무엇인가
- 실제 수신 fps가 30보다 낮은데 AVI 헤더에 30으로 고정하면 재생 시간과 속도는 어떻게 달라지는가
- 잘린 JPEG 프레임을 저장하면 어떤 증상이 나타나는가
  - `head -c -2 photo.jpg > truncated.jpg`로 EOI를 제거해 실제 USB 오류 없이 재현 가능
  - `head -c -2`: 파일의 맨 뒤 2바이트를 제외한 나머지 전체 출력(`-c`는 `--bytes`의 약자)
- SOI·EOI 검사만으로 내부 데이터의 무결성까지 보장할 수 있는가
  - 양 끝 표식이 온전해도 중간 바이트 손상은 검사를 통과
  - 일부 뷰어가 열어 주더라도 온전한 파일이라는 뜻은 아님

---

## 참고 자료 (References)

- **V4L2 API 문서 (Linux kernel)**: [https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/v4l2.html](https://www.kernel.org/doc/html/latest/userspace-api/media/v4l/v4l2.html)
- **AVI RIFF File Reference (Microsoft)**: [https://learn.microsoft.com/en-us/windows/win32/directshow/avi-riff-file-reference](https://learn.microsoft.com/en-us/windows/win32/directshow/avi-riff-file-reference)
