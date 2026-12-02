<!-- _class: lead -->

# 마이크로임베디드프로그래밍

## 실습 7 - 웹캠 기반 CCTV

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 실습 7 - 무엇을 만드는가 (What It Is)

- **정의**: USB 웹캠 영상에서 물체를 검출하고 결과를 **웹 페이지로 제공**하는 소형 CCTV(Closed-Circuit Television)
- **저장소**: GitHub의 `RyanJeong/mep-cctv`(주소는 `참고 자료` 슬라이드)

| 구성 요소 | 내용 |
| --- | --- |
| 객체 검출 | YOLOv8n이 찾은 물체를 사각형과 클래스명·신뢰도로 표시 |
| 음향 감지 | 평균을 뺀 RMS로 소리 유무 판단(신경망 모델 아님) |
| 결과 화면 | `/stream`으로 MJPEG 영상, `/status`로 JSON 지표 제공 |
| 호스트 지표 | 프로세스 CPU 사용률, 상주 메모리, CPU 온도를 1초마다 갱신 |

- **RMS**(Root Mean Square): 표본 값을 제곱해 평균한 뒤 제곱근을 취한 값, 소리의 세기를 나타냄
- **목표**: CCTV 자체가 아니라 **같은 모델을 두 방식으로 배포해 비용을 비교**

---

## 실습 7 - 용어 정리 (Key Terms)

- **객체 검출(object detection)**: 영상에서 물체의 종류와 위치(사각형)를 찾는 작업
- **YOLOv8n**: Ultralytics의 객체 검출 모델 YOLO(You Only Look Once) v8 중 가장 작은(nano) 버전
  - COCO(Common Objects in Context) 데이터셋의 80개 클래스(사람, 자동차, 컵 등)를 검출
- **신뢰도(confidence)**: 검출 결과가 맞을 가능성으로 모델이 출력하는 0~1 사이의 값
- **가중치(weights)**: 학습으로 정해진 모델의 수치 매개변수, YOLOv8n은 약 320만 개
- **추론(inference)**: 학습이 끝난 모델에 입력을 넣어 결과를 계산하는 과정

---

## 실습 7 - 용어 정리 (Key Terms) (Cont'd)

- **ONNX**(Open Neural Network Exchange): 모델의 연산 그래프와 가중치를 저장하는 표준 파일 형식(`.onnx`)
- **ONNX Runtime**: `.onnx` 파일을 읽어 추론을 수행하는 Microsoft의 라이브러리
- **TVM(Apache TVM)**: 모델 그래프를 대상 하드웨어용 기계어 코드로 컴파일하는 딥러닝 컴파일러
- **연산 커널(kernel)**: 합성곱처럼 연산 하나를 수행하도록 생성된 함수(운영체제 커널과 다름)
- **아티팩트(artifact)**: 빌드 결과로 만들어져 장치에 복사하는 파일 묶음(실행 파일, 라이브러리, 웹 자원)

---

## 실습 7 - 앞선 실습이 모두 등장 (Everything Returns)

| 이 프로젝트의 요소 | 배운 곳 |
| --- | --- |
| Docker 크로스 컴파일 | 실습 1 |
| 공유 상태와 스레드 분리 | 실습 4 |
| HTTP로 결과 내보내기 | 실습 4 |
| ALSA 오디오 캡처와 RMS | 실습 5 |
| V4L2 MJPEG 캡처 | 실습 6 |
| 전력·발열과 스로틀링 | 1·2장 |

- **ALSA**(Advanced Linux Sound Architecture), **V4L2**(Video4Linux2), **MJPEG**(Motion JPEG)
- **새 요소**: 모델 변환·튜닝, 배포 자동화(CI/CD), 라이선스 경계
  - 7장 "모델 변환과 기술 보안", 8장 "CI/CD, 라이선스, 배포"의 내용을 실제 프로젝트에 적용

---

## 실습 7 - 시스템 구성 (Architecture)

```text
USB webcam --V4L2--> capture --> decode, resize --> detector (YOLOv8n)
                                                          |
                                                     draw boxes
                                                          |
USB mic ----ALSA---> sound check (RMS) ---+          JPEG encode
                                          |               |
host metrics (CPU, memory, temp) ---------+---> HTTP server
                                                    |
                         browser <-- /stream (MJPEG), /status (JSON)
```

- **스레드 분리**: 캡처·추론·전송의 주기가 서로 다르므로 실습 4와 같은 구조로 분리
- **전처리**: 카메라의 MJPEG 프레임을 픽셀로 디코딩한 뒤 모델 입력 크기로 축소
- **사각형 일치**: 사각형을 프레임에 그린 뒤 JPEG으로 인코딩하므로 영상과 사각형이 항상 일치
  - 좌표를 따로 보내 브라우저가 그리면 영상과 좌표의 도착 시점이 달라 어긋날 수 있음

---

## 실습 7 - 입력 크기 선택 (Input Size)

- **입력 크기**: YOLOv8 기본값 640×640이 아니라 **320×320**으로 동작
  - 카메라 캡처 크기(640×480)와 별개이며, 캡처한 프레임을 320×320으로 변환해 입력
- **연산량**: 연산량은 픽셀 수에 비례하므로 한 변을 절반으로 줄이면 약 4분의 1
- **출력 형태**: `[1, 84, 2100]`
  - 84: 사각형 좌표 4개 + 클래스별 점수 80개
  - 2100: 후보 위치 수, 320 입력에서 40² + 20² + 10² = 2100
- **선택 이유**: 라즈베리파이 4에서 실시간으로 쓸 수 있는 속도를 얻기 위함

### 대가 (Trade-offs)

- **정확도**: 물체가 화면에서 작게 보일수록 검출 정확도 하락
- **일관성**: 크기를 바꾸려면 같은 크기로 모델을 다시 내보내고 다시 튜닝해야 함

---

## 실습 7 - 두 가지 모드 (Two Modes)

- **공통**: 같은 C API(`include/cctv/cctv.h`), 같은 공유 라이브러리(`libcctv`), 같은 모델, 같은 입력 크기
- **차이**: 모델을 실행하는 방법 하나뿐

| 모드     | 빌드 옵션            | 라즈베리파이에 복사하는 파일                     |
| -------- | -------------------- | ------------------------------------------------ |
| `onnx`   | `-DCCTV_MODE=onnx`   | `libcctv.so` + ONNX Runtime 라이브러리 + `.onnx` |
| `native` | `-DCCTV_MODE=native` | `libcctv.so` **하나**(TVM 런타임 정적 링크)      |

- **`onnx`**: 런타임 라이브러리와 모델 파일이 장치에 **따로** 필요
  - 모델 파일 크기 추정: 가중치 약 320만 개 × 4바이트(FP32, 32비트 부동소수점) ≈ 약 13MB
- **`native`**: TVM이 생성한 연산 커널과 가중치가 `libcctv.so` 안에 들어감
  - 파일 수는 줄지만 가중치만큼 라이브러리가 커지므로, 크기는 폴더 전체로 비교(과제 2)

---

## 실습 7 - 모델을 코드로 컴파일하기 (Model to Code)

| 관점        | 추론 런타임 방식(`onnx`)                | 코드 컴파일 방식(`native`)           |
| ----------- | --------------------------------------- | ------------------------------------ |
| 배포 단위   | 런타임 + 모델 파일                      | 라이브러리 하나                      |
| 실행 방식   | 런타임이 그래프를 읽어 연산별 커널 호출 | 그래프 전체를 미리 **기계어**로 변환 |
| 의존성      | 런타임 버전에 묶임                      | 별도 설치 없음                       |
| 가중치 위치 | `.onnx` 파일                            | `libcctv.so` 내부 상수               |

- **배포 단순화**: 장치에 설치할 런타임이 없으므로 런타임 버전 충돌이 생기지 않음
- **실습 1과의 관계**: 호스트에서 만든 결과물을 복사만 하면 되는 크로스 컴파일과 같은 논리
- **보안 관점**: 가중치가 라이브러리의 상수로 들어갈 뿐 암호화되지는 않음

---

## 실습 7 - 컴파일만으로는 빨라지지 않는다 (Autotuning)

- **스케줄(schedule)**: 연산 커널의 루프를 실행하는 방법의 조합
  - 루프 나누기(타일링), SIMD(Single Instruction, Multiple Data)로 묶기(벡터화), 코어에 나누기(병렬화)
- **스케줄의 영향**: 같은 모델·같은 기계에서도 스케줄에 따라 연산 커널의 실행 시간이 크게 달라짐
  - 튜닝하지 않은 기본 스케줄은 런타임 라이브러리의 최적화된 커널보다 훨씬 느릴 수 있음
- **오토튜닝(autotuning)**: 후보 스케줄을 실제 기계에서 실행·측정해 가장 빠른 스케줄을 고르는 과정
- **튜닝 DB**: 연산별로 고른 스케줄을 저장한 기록, 컴파일 시 적용해 커널을 생성

---

## 실습 7 - 컴파일만으로는 빨라지지 않는다 (Autotuning) (Cont'd)

### 스케줄은 측정한 기계에만 최적 (Schedules Belong to the Machine)

- **원인**: 코어 수, 캐시 크기, SIMD 폭이 다르면 가장 빠른 스케줄도 달라짐
- **결과**: 다른 기계에서 튜닝한 DB를 적용하면 컴파일은 되지만 대상 기계에서 느리게 실행될 수 있음
- **원칙**: 배포할 기계와 같은 모델의 보드에서 튜닝
  - 호스트는 후보 생성과 컴파일, 대상 보드는 후보 실행과 측정을 맡는 원격 튜닝이 일반적
- **비용**: 후보마다 실제로 실행해 측정하므로 기본 3000회 기준 라즈베리파이 4에서 1시간 이상 소요
- **저장소의 선택**: 라즈베리파이 4에서 만든 튜닝 DB를 함께 제공하므로 이 실습에서는 재튜닝 불필요
  - 다른 보드에서 재튜닝할 때: `--pi`에 보드 주소(필수), `--user`에 SSH 계정 지정
  - `--pi-python`: 보드의 시스템 Python이 TVM을 불러오지 못할 때 쓰는 별도 인터프리터
  - macOS 호스트에서는 로컬 네트워크 권한을 허용한 터미널에서 직접 실행

```bash
./scripts/tune-on-pi.sh --pi <pi-host> --user <user> \
  --pi-python '$HOME/.local/cctv-tune/python/bin/python3.11'
```

---

## 실습 7 - 빌드 구성 (Who Builds What)

- **역할 분담**: 두 대가 관여하며, **라즈베리파이에서는 아무것도 컴파일하지 않음**

| 역할         | 하는 일                | 필요 조건                                           |
| ------------ | ---------------------- | --------------------------------------------------- |
| 호스트       | 모델 변환, 크로스 빌드 | Docker(Buildx), Python 변환 환경, 여유 디스크 수 GB |
| 라즈베리파이 | 실행만                 | 64비트 OS, 시스템 glibc와 ALSA 라이브러리           |

- **glibc**(GNU C Library): Linux의 표준 C 라이브러리
- **자체 포함 아티팩트**: 필요한 라이브러리를 폴더 안에 함께 두고 `$ORIGIN` 런패스로 찾음
  - **런패스(RPATH)**: 실행 파일에 기록된 공유 라이브러리 검색 경로
  - **`$ORIGIN`**: 실행 파일이 있는 디렉터리, 폴더째 옮겨도 `LD_LIBRARY_PATH` 설정 불필요
- **설치 불필요**: 라즈베리파이에는 Python, Docker, TVM을 설치하지 않음

---

## 실습 7 - 로컬 빌드와 시험 (Build and Test)

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release \
      -DCCTV_MODE=native -DCCTV_MODEL=placeholder -DBUILD_TESTS=ON
cmake --build build --parallel
ctest --test-dir build --output-on-failure

./build/cctv_app --host 127.0.0.1 --port 8080 --static app/static
```

- **요구 사항**: CMake 4.0 이상, C++14 컴파일러, 의존성(GoogleTest 등)을 받기 위한 네트워크
  - TVM 연동 부분은 C++17로 빌드
- **자리표시자(placeholder)**: 모델이 없을 때 대신 링크되어 검출 결과 0개를 반환하는 구현
  - 저장소를 막 복제한 상태에서도 빌드와 시험이 통과
  - 파이프라인 동작만 확인하며 객체 검출은 확인하지 않음
- **장치가 없을 때**: 카메라·마이크를 열 수 없으면 합성 영상(`synthetic`)과 무음(`silent`)으로 대체

---

## 실습 7 - 아티팩트 만들기 (Producing `dist/`)

```bash
# 1. conversion virtualenv (host only, never on the Pi)
python3.11 -m venv .venv-convert
.venv-convert/bin/pip install -r models/convert/requirements.txt
# 2. export yolov8n.onnx at 320x320
./models/download.sh
# 3. compile with the committed tuning database
.venv-convert/bin/python models/convert/tvm_compile.py \
  --onnx models/onnx/yolov8n.onnx \
  --input-name images --input-shape 1,3,320,320 \
  --out yolov8n_tuned --target arm64 \
  --emit-embed src/backend_native/generated \
  --tune-db models/tuning/rpi4
# 4. cross-build both artifacts into dist/
./scripts/build-pi-artifacts.sh
```

---

## 실습 7 - 아티팩트 만들기 (Producing `dist/`) (Cont'd)

- **1단계**: Python 3.11로 만드는 변환 전용 가상 환경, PyTorch와 TVM을 포함해 수 GB 필요
- **2단계**: Ultralytics 가중치를 320×320 입력의 `yolov8n.onnx`로 내보냄
- **3단계**: 튜닝 DB를 적용해 aarch64용 연산 커널(`.o`)과 가중치를 `generated/`에 생성
  - `--input-shape`를 생략하면 기본값 `1,3,640,640`이 적용되어 라이브러리와 맞지 않음
  - 컴파일 출력의 적용 스케줄 수가 0에 가까우면 DB가 적용되지 않은 것
  - 저장소 DB의 적용 스케줄 수: `92 parallel`, `144 vectorized`
- **4단계**: Docker Buildx로 두 모드를 크로스 빌드해 `dist/pi4-onnx`, `dist/pi4-native`에 저장
  - 실습 1처럼 호스트 OS와 무관하게 같은 빌드 환경에서 aarch64 바이너리 생성

---

## 실습 7 - 라즈베리파이에서 실행 (Running on the Pi)

```bash
scp -r dist/pi4-onnx dist/pi4-native <user>@<pi-host>:~/

# on the Pi: join the device groups, then log out and back in
sudo usermod -aG video,audio "$USER"
cd ~/pi4-native && ./cctv_app --port 8080 --token '<local-access-token>'
# then open http://<pi-host>:8080/?token=<local-access-token>
```

- **`<user>`, `<pi-host>`**: 라즈베리파이의 계정명과 주소(IP 또는 호스트 이름)
  - 2022년 이후 이미지는 기본 계정 `pi`를 만들지 않음
- **장치 확인**: 시작 배너에 `video source : v4l2:/dev/video0`이 보여야 정상
  - `synthetic` 또는 `silent`이면 장치를 열지 못했음을 뜻함
- **동시 실행 금지**: 두 모드가 같은 카메라와 포트를 사용하므로 하나씩 실행
- **접근 제한**: `--token`을 주면 `/stream`, `/status`에 `?token=`이 없거나 틀릴 때 401 응답
  - 생략하면 같은 네트워크의 누구나 영상을 볼 수 있음(시작 시 경고 출력)
  - TLS(Transport Layer Security) 없는 HTTP이므로 신뢰할 수 있는 로컬 네트워크에서만 사용

---

## 실습 7 - 전력과 발열 (Power and Heat)

- **스로틀링**: 전압 부족이나 과열 시 펌웨어가 CPU 클록을 낮추는 동작
  - 프로그램에는 오류가 전달되지 않고 속도만 떨어짐(저전압은 커널 로그에 경고가 남음)
- **발열**: 방열 없이 추론을 계속하면 SoC(System on Chip) 온도가 80℃에 도달해 프레임률이 떨어짐

```bash
vcgencmd get_throttled   # 0x0 is healthy
vcgencmd measure_temp
```

- **`get_throttled` 예**: `0x50005`는 저전압과 스로틀링이 현재 발생 중이며, 부팅 이후에도 발생했음을 의미

---

## 실습 7 - 전력과 발열 (Power and Heat) (Cont'd)

### 문제 해결 (Troubleshooting)

| 증상                         | 원인과 조치                                |
| ---------------------------- | ------------------------------------------ |
| `cannot execute binary file` | 32비트 OS, `uname -m`이 `aarch64`인지 확인 |
| 공유 라이브러리를 찾지 못함  | 아티팩트 폴더 일부만 복사, 폴더 전체 복사  |
| `video source : synthetic`   | 카메라를 열지 못함, `video` 그룹 확인      |
| 시간이 지나며 프레임률 하락  | 열 스로틀링, 방열판·팬 장착                |
| `native`만 느림              | 튜닝 DB 미적용, 컴파일 출력 확인           |
| 앱 시작 시 재부팅            | 저전압, 5V/3A 전원·USB 전원 공급 허브 사용 |

---

## 실습 7 - 성능 측정 방법 (How to Measure)

- **fps**(frames per second): 초당 처리한 프레임 수
- **측정 범위 명시**: 추론 단독인지, 캡처·추론·그리기·인코딩을 포함한 파이프라인 전체인지 구분
  - 범위가 다른 수치는 서로 비교하지 않음
- **조건 고정**: 보드 모델, 카메라 해상도, 방열 상태, 시작 온도를 같게 맞춘 뒤 측정
- **반복과 범위**: 여러 번 측정해 평균과 최솟값~최댓값을 함께 기록
- **결과 해석**: 두 모드의 관측 범위가 겹치면 차이를 성능 차이로 단정하지 않음

| 모드 | 측정 범위 | 평균 fps | 관측 범위 | 시작·종료 온도 |
| --- | --- | --- | --- | --- |
| `onnx` | 파이프라인 | | | |
| `native` | 파이프라인 | | | |

---

## 실습 7 - 성능 비교 자동화 (Benchmark)

```bash
# compare.py builds and runs on the host: compile the model for the host first
.venv-convert/bin/python models/convert/tvm_compile.py \
  --onnx models/onnx/yolov8n.onnx \
  --input-name images --input-shape 1,3,320,320 \
  --out yolov8n_tuned --target host \
  --emit-embed src/backend_native/generated
.venv-convert/bin/python bench/compare.py --real-model
cat bench/reports/comparison.md
```

- **호스트용 컴파일**: 3단계의 aarch64 커널은 호스트 빌드에 링크되지 않으므로 `--target host`로 다시 생성
- **덮어쓰기 주의**: 같은 `generated/`를 쓰므로 라즈베리파이 아티팩트를 만들기 전에 3단계를 다시 실행
- **해석 주의**: 튜닝 DB는 라즈베리파이용이므로 호스트의 `native` 수치로 보드 성능을 판단하지 않음

---

## 실습 7 - 성능 비교 자동화 (Benchmark) (Cont'd)

- **측정 방법**: 두 모드를 각각 **별도로 빌드한 프로세스**에서 측정해 서로 영향을 주지 않게 함
- **측정 항목**: 지연 시간, 최대 상주 메모리(peak RSS, Resident Set Size), 라이브러리 크기
- **`--real-model` 생략 시**: `native`는 자리표시자를 측정하므로 추론 성능 비교가 아님
- **기록 원칙**: 같은 측정값은 한 가지 형태로만 기록
  - fps는 `1000 / 지연(ms)`이므로 함께 적으면 반올림 차이로 두 값이 어긋날 수 있음

---

## 실습 7 - CI/CD (GitHub Actions)

- **연결**: 8장 "CI/CD, 라이선스, 배포"에서 다룬 파이프라인을 이 저장소에 적용
- **구성 확인**: 저장소의 `.github/workflows/`에서 워크플로별 작업 확인

| 구분             | 예                                                            |
| ---------------- | ------------------------------------------------------------- |
| CI에서 검증 가능 | 모드별 빌드, 단위 테스트, 새니타이저, 커버리지, 의존성 점검   |
| CI에서 검증 불가 | 실제 모델의 추론 정확도·속도, 카메라·마이크 입출력, 발열      |

- **새니타이저(sanitizer)**: 실행 중 메모리 오류·데이터 경쟁을 검출하도록 계측하는 컴파일러 기능
- **자리표시자의 역할**: 모델 없이도 CI가 빌드와 파이프라인을 검증할 수 있게 함
- **한계**: 자리표시자 시험을 통과해도 대상 장치에서의 동작은 별도로 확인해야 함

---

## 실습 7 - 라이선스 경계 (License)

- **카피레프트(copyleft)**: 파생 저작물도 같은 라이선스로 소스를 공개하도록 요구하는 방식
- **AGPL-3.0**(GNU Affero General Public License): 네트워크로 제공할 때도 소스 제공 의무 부과
  - 대상: 수정한 프로그램을 네트워크로 이용하는 사용자
- **YOLOv8**: Ultralytics가 AGPL-3.0 또는 별도의 상용 라이선스로 제공
- **퍼미시브(permissive) 라이선스**: 저작권 고지만 유지하면 수정, 배포, 상용 이용을 허용
  - 프로젝트 소스: Apache-2.0
  - 의존성
    - ONNX Runtime(MIT), TVM(Apache-2.0), GoogleTest(BSD-3-Clause)
    - cpp-httplib(MIT), stb(MIT 또는 퍼블릭 도메인)

---

## 실습 7 - 라이선스 경계 (License) (Cont'd)

### 기억할 경계 (Obligations)

- **의무 발생**: 바이너리로 배포하거나 수정본을 네트워크 서비스로 운영하면 AGPL 의무 발생
- **저장소 공개만으로는 부족**: 배포·운영 형태마다 각 구성 요소의 소스 제공 의무를 따로 확인
- **`native` 모드**: 가중치를 기계어 코드로 컴파일해도 AGPL 의무가 사라지지 않음
- **상용 운영**: AGPL 의무를 모두 이행하거나 Ultralytics의 상용 라이선스를 구매

---

## 실습 7 - 과제 (Tasks)

1. 저장소를 막 복제한 상태에서 빌드와 테스트를 통과시키고 자리표시자 동작을 확인
2. 두 모드의 아티팩트를 만들어 `du -sh dist/pi4-*`로 **폴더 크기**를 비교
3. 라즈베리파이에서 두 모드를 차례로 실행해 "성능 측정 방법"의 표를 채움
4. 팬 유무에 따른 5분간 프레임률 변화를 그래프로 제시
5. `bench/compare.py --real-model`을 실행해 보고서를 첨부

### 고찰 항목

- 모델을 코드로 컴파일했을 때 **성능 외에** 무엇이 좋아지는가
- 오토튜닝 DB가 없으면 왜 느린가, 그리고 왜 기계마다 달라야 하는가
- 과제 5의 호스트 결과에서 `native`가 `onnx`보다 느린 이유를 튜닝 DB와 연결해 설명
- 이 프로젝트를 상용으로 쓰려면 무엇을 해결해야 하는가

---

## 한 학기 정리 (Course Summary)

| 실습 | 핵심 내용                                            |
| ---- | ---------------------------------------------------- |
| 1    | 호스트에서 타깃 바이너리를 만들고 환경을 고정하는 법 |
| 2    | 디지털 입출력, 디바운스, PWM, 상태 기계              |
| 3    | 비트뱅잉, SPI, 펄스 폭 측정 방식의 차이              |
| 4    | 주기가 다른 일의 분리와 공유 상태 보호               |
| 5    | 장치가 속도를 정하는 입력과 오버런 처리              |
| 6    | 버퍼를 주고받는 스트리밍 I/O와 컨테이너 기록         |
| 7    | 모델 관리, 배포 자동화, 라이선스 경계                |

- **PWM**(Pulse Width Modulation): 펄스의 폭으로 평균 출력을 조절하는 방식
- **SPI**(Serial Peripheral Interface): 클록 선을 공유하는 동기식 직렬 통신 방식

---

## 참고 자료 (References)

- **mep-cctv 저장소**: [https://github.com/RyanJeong/mep-cctv](https://github.com/RyanJeong/mep-cctv)
- **Ultralytics License**: [https://www.ultralytics.com/license](https://www.ultralytics.com/license)
- **ONNX Runtime**: [https://onnxruntime.ai/](https://onnxruntime.ai/)
- **Apache TVM 문서**: [https://tvm.apache.org/docs/](https://tvm.apache.org/docs/)
