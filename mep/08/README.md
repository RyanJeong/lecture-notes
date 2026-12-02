<!-- _class: lead -->

# 마이크로임베디드프로그래밍

## CI/CD, 라이선스, 배포

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 자동화의 출발점: 버전 관리 (Version Control)

- **버전 관리**: 소스 코드의 변경 이력을 작성자·시점·내용과 함께 기록하는 활동
- **도구**: 분산 버전 관리 시스템 Git, 원격 저장소·협업 플랫폼 GitHub

| 개념 | 정의 |
| :--- | :--- |
| **커밋(Commit)** | 하나의 논리적 변경을 기록하는 최소 단위 |
| **브랜치(Branch)** | `main`과 분리되어 진행되는 독립 작업 흐름 |
| **풀 리퀘스트**(PR, Pull Request) | 병합 전 코드 검토와 자동 검증을 요청하는 절차 |
| **태그(Tag)** | 특정 커밋에 붙이는 고정 이름(예: 릴리스 버전 `v1.2.0`) |

![h:180 center](img/00-github-flow.png)

- **임베디드에서의 의미**: 장치마다 설치한 태그와 보드 개정판(revision)을 기록
  - 현장 결함을 같은 소스·같은 보드로 재현 가능
- **자동화와의 연결**: 푸시·풀 리퀘스트는 빌드·테스트를, 태그는 릴리스를 자동으로 시작하는 실행 조건

---

## CI/CD란 (What CI/CD Is)

- **CI**(Continuous Integration, 지속적 통합): 푸시·풀 리퀘스트마다 빌드와 테스트를 자동 수행
- **CD의 두 가지 뜻**: Continuous Delivery(지속적 제공)와 Continuous Deployment(지속적 배포)를 모두 가리킴

| 구분 | 지속적 제공 | 지속적 배포 |
| :--- | :--- | :--- |
| **자동화 범위** | 빌드·테스트·패키징까지 | 운영 환경 반영까지 |
| **운영 반영** | 사람이 시점을 정해 승인 | 검증을 통과하면 즉시 자동 반영 |
| **전제 조건** | CI | 지속적 제공 + 자동 롤백·상태 감시 |
| **적합한 예** | 현장 장치 펌웨어 | 웹 서비스 |

- **임베디드가 지속적 제공을 택하는 이유**: 현장 장치에 잘못된 버전이 배포되면 원격 복구가 실패할 경우 현장 방문이 필요함

---

## CI/CD란 (What CI/CD Is) (Cont'd)

### 도입 효과

- **도입 전 문제**: 특정 개발자 PC에서만 빌드되는 코드가 병합되어 다른 개발자의 빌드 실패
- **환경 일관성**: 워크플로 파일에 빌드 환경을 명시해 개발자별 환경 차이로 인한 실패 감소
- **결함 조기 발견**: 커밋 직후 검증하므로 결함 원인의 범위가 해당 커밋으로 좁혀짐
- **수정 비용 절감**: 결함이 오래 남을수록 그 위에 쌓인 코드가 늘어 수정 범위가 커짐
- **인적 오류 방지**: 버전 태깅, 정적 분석, 패키징 등 반복 절차를 스크립트로 자동화

---

## CI/CD 파이프라인 전체 구성 (Pipeline Overview)

![center](img/32-deploy-pipeline.png)

- **파이프라인**: 커밋부터 장치 운영까지 각 단계를 순서대로 자동 실행하는 흐름

```text
commit
  -> CI: build, unit tests, coverage gate
  -> supply chain: SBOM, CVE scan, action pinning, license check
  -> release: version tag, cross-compiled arm64 package, CHANGELOG
  -> deploy: transfer to the target device, register a systemd service
  -> operate: health check, logs, rollback
```

- **게이트(Gate)**: 앞 단계가 실패하면 다음 단계로 진행하지 않는 검사 지점

---

## GitHub Actions (GHA)

![center](img/27-gha-run.png)

- **GitHub Actions**: GitHub 저장소 이벤트와 연동되는 GitHub 제공 CI/CD 플랫폼
- **워크플로(Workflow)**: `.github/workflows/`에 YAML(YAML Ain't Markup Language) 파일로 작성하는 자동화 절차
- **이벤트(`on:`)**: 워크플로 실행 조건(`push`, `pull_request` 등)
- **잡(Job)**: 하나의 러너에서 순서대로 실행되는 스텝의 묶음, 잡끼리는 기본적으로 병렬 실행
- **스텝(Step)**: 셸 명령(`run:`) 또는 재사용 액션(`uses:`) 하나
- **러너(Runner)**: 잡을 실행하는 머신, GitHub 호스팅 러너는 잡마다 새로 만들고 폐기하는 가상 머신

---

## GitHub Actions (GHA) (Cont'd - 1)

```yaml
name: CI
on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
      - name: Configure
        run: cmake -B build -DCMAKE_BUILD_TYPE=Debug -DBUILD_TESTING=ON
      - name: Build
        run: cmake --build build -j
      - name: Test
        run: ctest --test-dir build --output-on-failure
```

- `uses: actions/checkout@...`: 내 저장소의 소스를 러너에 내려받는 공식 액션
- `runs-on`: 러너 이미지 지정, `ubuntu-latest`는 가리키는 버전이 바뀌므로 버전을 명시
- `ctest`: 테스트가 하나라도 실패하면 0이 아닌 종료 코드를 반환해 잡을 실패 처리

---

## GitHub Actions (GHA) (Cont'd - 2)

### `uses:` 구문 읽기 (Reading a `uses:` Line)

```text
uses: actions/checkout @ 11bd71901bbe5b1630ceea73d27597364c9af683  # v4.2.2
      ^^^^^^^^^^^^^^^   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^    ^^^^^^
      owner/repository  commit in THAT repository                   comment
      of the action     (not a commit of your project)
```

- **`actions/checkout`**: GitHub의 `actions` 조직이 공개한 `checkout` 저장소, 즉 액션 프로그램의 소스 위치
- **해시**: `actions/checkout` 저장소의 커밋
- **`# v4.2.2`**: 해시가 어떤 버전인지 사람이 알아보기 위한 주석
- **실행 순서**
  1. 러너가 `actions/checkout`의 해당 커밋에서 액션 프로그램(`action.yml`, `dist/index.js`)을 내려받음
  2. 러너가 그 프로그램을 Node.js로 실행
  3. 프로그램이 **내 저장소에서 워크플로를 실행시킨 커밋**을 작업 디렉터리에 가져옴

---

## GitHub Actions (GHA) (Cont'd - 3)

### 직접 `git` 명령을 쓰지 않는 이유 (Why `actions/checkout`)

- **출발점**: 러너의 작업 디렉터리는 비어 있으므로 `git checkout`·`git pull`만으로는 소스를 받을 수 없음
- **`git pull`의 문제**: 브랜치의 최신 커밋을 가져오므로 그사이 새 커밋이 푸시되면 다른 커밋을 검증

| 처리할 문제 | 직접 작성 | `actions/checkout` |
| :--- | :--- | :--- |
| **검증할 커밋** | 이벤트별로 직접 계산 | 실행시킨 커밋을 자동 선택 |
| **비공개 저장소 인증** | 토큰을 직접 주입 | 자동 주입, 잡 종료 시 제거 |
| **다운로드 크기** | 얕은 복제 옵션 직접 지정 | 기본값으로 커밋 1개만 가져옴 |
| **서브모듈** | 명령 추가 작성 | 옵션 한 줄 |

- **결론**: 직접 작성도 가능하지만 저장소마다 같은 처리를 반복하고 실수하기 쉬우므로 공용 액션 사용

---

## 임베디드 CI의 특수성 (Embedded CI)

- **물리적 제약**: 클라우드 러너에는 라즈베리파이의 GPIO(General-Purpose Input/Output) 핀과 센서가 없음
- **아키텍처 차이**: 기본 러너는 x86_64, 라즈베리파이(64-bit OS)는 AArch64

| 검증 항목 | 가능 여부 | 구현 방식 |
| :--- | :---: | :--- |
| **호스트 빌드·테스트** | 가능 | x86_64 러너(`ubuntu-24.04`) |
| **arm64 네이티브 빌드·테스트** | 가능 | arm64 러너(`ubuntu-24.04-arm`) |
| **크로스 컴파일** | 가능 | AArch64 툴체인 파일로 배포용 바이너리 생성 |
| **정적 분석·포맷 검사** | 가능 | Clang-Tidy, Clang-Format |
| **GPIO 제어** | 조건부 | 보드를 연결한 자체 호스팅 러너 |
| **센서 타이밍 측정** | 조건부 | 보드·오실로스코프 연계 환경 |

---

## 임베디드 CI의 특수성 (Embedded CI) (Cont'd - 1)

### 자체 호스팅 러너 (Self-Hosted Runner)

- **정의**: 직접 관리하는 장치에 러너 에이전트를 설치해 잡을 실행하는 방식
- **용도**: 실제 보드에 설치하면 GPIO·센서를 사용하는 하드웨어 테스트 자동화 가능
- **호스팅 러너와의 차이**: 잡이 끝나도 장치 상태가 남으므로 테스트 간 영향을 직접 정리해야 함
- **보안 주의**: 공개 저장소에서는 외부인의 풀 리퀘스트가 보드에서 임의 코드를 실행할 수 있음
  - GitHub 권장: 자체 호스팅 러너는 비공개 저장소에서만 사용
- **성능 측정**: arm64 러너는 라즈베리파이와 명령어 집합은 같지만 CPU 코어가 다르므로 성능은 실제 보드에서 측정

---

## 임베디드 CI의 특수성 (Embedded CI) (Cont'd - 2)

### 자체 호스팅 러너 구성 (Setting Up a Self-Hosted Runner)

```bash
# on the Pi, as a normal user (config.sh refuses to run as root)
mkdir actions-runner && cd actions-runner
curl -L -o runner.tar.gz <download URL shown on the GitHub page>
tar xzf runner.tar.gz
./config.sh --url https://github.com/OWNER/REPO --token <TOKEN> --labels rpi4
sudo ./svc.sh install && sudo ./svc.sh start   # keep it running as a service
```

- **등록 절차**: 저장소의 Settings → Actions → Runners → New self-hosted runner
  - Linux·ARM64를 고르면 위 명령과 토큰이 표시됨
  - 등록 토큰은 1시간 뒤 만료되므로 화면을 연 뒤 바로 등록
- **러너 선택**: 잡의 `runs-on:`에 라벨을 적으면 그 라벨을 **모두** 가진 러너가 잡을 실행
  - 예: `runs-on: [self-hosted, rpi4]`는 `--labels rpi4`로 등록한 보드에서만 실행됨
- **지원 환경**: Linux·Windows·macOS, 라즈베리파이는 64비트 OS에 ARM64 패키지 사용
- **네트워크**: 러너가 GitHub에 HTTPS로 먼저 접속해 잡을 받아 오므로 외부로 나가는 인터넷 연결만 필요
  - 외부에서 들어오는 포트를 열 필요가 없어 공유기 뒤에서도 동작
- **유지 조건**: 러너 하나는 한 번에 잡 하나만 실행, 14일 이상 연결되지 않으면 등록이 자동 해제

---

## 빌드 매트릭스 (Build Matrix)

![h:140 center](img/28-build-matrix.png)

- **빌드 매트릭스**: 여러 설정 변수의 조합마다 잡을 하나씩 자동 생성하는 기능

```yaml
runs-on: ${{ matrix.os }}
strategy:
  fail-fast: false
  matrix:
    os: [ubuntu-24.04, ubuntu-24.04-arm]
    build_type: [Debug, Release]
    simd: ["ON", "OFF"]
    exclude:
      - os: ubuntu-24.04
        simd: "ON"
```

- **조합 수**: 2 × 2 × 2 = 8개 중 x86_64의 NEON 조합 2개를 제외한 6개 잡을 병렬 실행
- **변수 참조**: 스텝에서 `-DUSE_NEON=${{ matrix.simd }}`처럼 현재 조합 값 사용
- `fail-fast: false`: 한 조합이 실패해도 나머지 조합을 끝까지 실행

---

## 빌드 매트릭스 (Build Matrix) (Cont'd)

### 매트릭스가 검증하는 범위

- **두 구현 경로 검증**: NEON 경로와 스칼라 경로를 함께 빌드·테스트해 한쪽만 깨지는 회귀 방지
  - **SIMD**(Single Instruction, Multiple Data): 명령어 하나로 여러 데이터를 동시에 처리하는 방식
  - **NEON**: Arm 프로세서의 SIMD 명령어 집합
  - **스칼라 경로**: SIMD 없이 한 번에 데이터 하나를 처리하는 대체 구현
- **아키텍처 검증**: x86_64(스칼라)와 arm64(NEON·스칼라)에서 같은 테스트 통과 확인
- **제외 조합**: x86_64에는 NEON 명령어가 없으므로 `exclude`로 해당 조합 제거
- **따옴표 처리**: YAML 1.1에서 따옴표 없는 `on`·`off`는 불리언으로 해석될 수 있어 문자열로 명시

---

## 테스트 가능한 설계 (Testable Design)

### 하드웨어 접근 코드와 순수 로직의 분리

- **순수 로직(Pure Logic)**: 하드웨어에 접근하지 않고 입력값만으로 결과를 계산하는 함수
  - 예: 초음파 센서의 에코 펄스 길이(µs)를 거리(cm)로 변환하는 `ToCm(echo_us)`
  - 예: ADC(Analog-to-Digital Converter) 원시 값을 전압(V)으로 변환하는 `AdcToVoltage(raw)`
- **결합 설계의 한계**: GPIO 읽기와 계산이 한 함수에 섞이면 보드 없이 테스트할 수 없음
- **분리 설계의 이점**: 계산 함수만 따로 호출해 클라우드 러너에서 자동 검증
- **역할 분담**: 하드웨어 접근 코드는 실물 보드에서 체크리스트로 점검, 계산 로직은 CI에서 자동 검증

---

## 단위 테스트 (Unit Testing)

- **단위 테스트**: 함수·클래스 하나를 독립적으로 호출해 출력이 명세와 같은지 검증
- **GoogleTest**: Google이 개발해 널리 쓰이는 C++ 테스트 프레임워크

```cpp
#include <gtest/gtest.h>

double ToCm(double echo_us) { return echo_us / 58.0; }

TEST(UltrasonicTest, ConvertsEchoToCm) {
  EXPECT_NEAR(10.0, ToCm(580.0), 1e-6);
}
```

- `58.0`: 음속(약 343 m/s) 기준으로 1 cm를 왕복하는 데 걸리는 시간(약 58 µs)
- `TEST(테스트 스위트, 테스트 이름)`: 독립된 테스트 케이스를 등록하는 매크로
  - **테스트 스위트**: 관련 테스트를 묶는 이름, 보통 검사 대상을 따라 지음(예: `UltrasonicTest`)
  - **테스트 이름**: 그 묶음 안에서 확인하는 동작 하나(예: `ConvertsEchoToCm`)
  - 결과는 `UltrasonicTest.ConvertsEchoToCm`처럼 합친 이름으로 출력됨
  - `--gtest_filter=UltrasonicTest.*`로 묶음만 골라 실행 가능
- `EXPECT_NEAR(값1, 값2, 허용 오차)`: 두 값의 차이가 허용 오차 이내인지 검증(부동소수점 비교용)

---

## GoogleTest 빌드 설정 (GoogleTest Build Setup)

```cmake
cmake_minimum_required(VERSION 3.14)
project(Sensors VERSION 1.4.2 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
include(CTest)
include(FetchContent)

FetchContent_Declare(googletest
  GIT_REPOSITORY https://github.com/google/googletest.git
  GIT_TAG        v1.15.2)
FetchContent_MakeAvailable(googletest)

add_executable(ultrasonic_test ultrasonic_test.cc)
target_link_libraries(ultrasonic_test PRIVATE GTest::gtest_main)
include(GoogleTest)
gtest_discover_tests(ultrasonic_test)
```

---

## GoogleTest 빌드 설정 (GoogleTest Build Setup) (Cont'd)

- `project(... VERSION 1.4.2 ...)`: 프로젝트 버전, 뒤의 릴리스 자동화가 이 값을 읽어 태그 생성
- `include(CTest)`: `BUILD_TESTING` 옵션(기본값 `ON`)과 `ctest` 연동 활성화
- `FetchContent`: 구성(configure) 단계에서 지정한 버전의 소스를 내려받아 함께 빌드
- **버전 고정 이유**: GoogleTest 1.17 이상은 C++17을 요구(C++14 기준 프로젝트는 1.15.2 사용)
- `GTest::gtest_main`: `main()` 함수를 제공하므로 테스트 파일에 `main()` 작성 불필요
- `gtest_discover_tests()`: 테스트 실행 파일의 테스트 케이스를 CTest에 자동 등록
- **CI 연계**: 보드 없이 호스트 컴파일러로 센서 변환 식의 정확성 검증

---

## 커버리지 게이트 (Coverage Gate)

![h:160 center](img/29-coverage-report.png)

- **코드 커버리지(Code Coverage)**: 테스트가 실행한 코드의 비율을 나타내는 지표의 총칭
  - **라인 커버리지(Line Coverage)**: 실행된 소스 줄의 비율
  - **분기 커버리지(Branch Coverage)**: 조건문의 각 갈래(참·거짓)가 실행된 비율
- **두 지표의 차이**: `if (x > 0) y = 1;`은 `x = 1`만 시험해도 라인 100%지만 거짓 갈래는 검증되지 않음
- **커버리지 게이트**: 합의한 기준(예: 80%)보다 낮으면 CI를 실패 처리
- **측정 도구**
  - `--coverage`: GCC(GNU Compiler Collection)·Clang이 실행 횟수 기록 코드를 삽입하도록 하는 옵션
  - `lcov`: 테스트 실행 후 생성된 `.gcda` 파일을 모아 `coverage.info` 생성
  - `genhtml`: `coverage.info`를 줄 단위로 표시하는 HTML 보고서로 변환

> 높은 커버리지가 결함이 없음을 뜻하지는 않으나, 급격한 하락은 **테스트 부족의 신호**

---

## 커버리지 게이트 (Coverage Gate) (Cont'd)

```bash
# Build with coverage instrumentation and run tests
cmake -S . -B build-cov -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_CXX_FLAGS=--coverage -DCMAKE_EXE_LINKER_FLAGS=--coverage
cmake --build build-cov --parallel
ctest --test-dir build-cov --output-on-failure

# Capture data and remove external code (lcov 2.x)
lcov --capture --directory build-cov --output-file coverage.info
lcov --remove coverage.info '/usr/*' '*/_deps/*' '*/tests/*' \
     --ignore-errors unused --output-file coverage.info
genhtml coverage.info --output-directory coverage-html

# Gate: fail if line coverage is below 80% or the summary is missing
lcov --summary coverage.info 2>&1 | awk '
  /lines/ { sub("%", "", $2); found = 1; ok = ($2 >= 80) }
  END { exit !(found && ok) }'
```

- `--ignore-errors unused`: lcov 2.x에서 일치하는 파일이 없는 제외 패턴을 오류로 처리하지 않음
- `found`: 요약 줄을 찾지 못하면 실패 처리해 게이트가 검사 없이 통과하는 것을 방지

---

## 정직한 커버리지 (Honest Coverage)

- **측정 제외 대상**: 직접 작성하지 않은 코드(시스템 헤더 `/usr/*`, 서드파티 `_deps/`)와 테스트 코드
- **장치 I/O 코드**: 러너에서 실행할 수 없는 GPIO·SPI(Serial Peripheral Interface) 제어 코드는 별도 디렉터리로 분리
- **제외 원칙**: 러너에서 실행할 수 없는 코드만 제외하고, 제외한 코드는 실물 보드에서 별도 검증
- **수치 공개**: 제외 전후 수치와 제외 대상을 함께 공개해 수치 왜곡 방지
  - 공개 형식 예: `전체 N% / 순수 로직 M% (제외: drivers/)`

---

## 두 개의 게이트 (Two Gates, Not One)

- **이중 적용**: 같은 커버리지 기준(80%)을 CI 내부 게이트와 외부 서비스 Codecov에 함께 적용

| 게이트 | 강점 | 한계 |
| :--- | :--- | :--- |
| **CI 내부 게이트** | 외부 서비스·토큰 없이 항상 동작 | 기준값 미달 여부만 판정 |
| **Codecov** | 커밋 간 변화 추이, 풀 리퀘스트 코멘트 | 서비스 장애·인증 실패 시 판정 누락 |

- **기준값 일치**: 두 게이트의 기준을 같게 유지해 판정 불일치 방지
- **실행 순서**: 보고서 업로드를 먼저 수행한 뒤 게이트 판정(실패해도 원인 분석 자료 보존)

---

## 소프트웨어 공급망 (Software Supply Chain)

- **공급망**: 제품에 들어가는 외부 구성요소와 빌드에 쓰이는 도구 전체
  - 예: GoogleTest(빌드 시 다운로드), GitHub 액션(CI에서 실행), 오픈소스 라이브러리(제품에 포함)
- **공급망 공격**: 내 코드가 아니라 내가 가져다 쓰는 구성요소를 오염시켜 침투하는 공격
- **세 가지 점검**
  - 제품에 무엇이 들어 있는가 → SBOM
  - 알려진 취약점이 있는가 → CVE 스캔
  - CI가 실행하는 도구를 믿을 수 있는가 → 액션 고정
- **라이선스와의 연결**: 같은 구성요소 목록(SBOM)으로 라이선스 의무도 확인

---

## SBOM — 무엇이 들어 있는가 (Software Bill of Materials)

- **SBOM**(Software Bill of Materials): 배포물에 포함된 구성요소의 이름·버전·라이선스 목록
- **표준 형식**
  - **CycloneDX**: OWASP(Open Worldwide Application Security Project) 주도, 보안 분석 중심(`sbom.cdx.json`)
  - **SPDX**(Software Package Data Exchange): Linux Foundation 주도, 라이선스 표기 중심(ISO/IEC 5962)
- **활용**: 새 취약점이 공개되면 소스 전체를 뒤지지 않고 SBOM 검색으로 영향받는 제품 식별
  - 예: 2021년 Log4j 취약점 공개 시 해당 라이브러리 포함 여부를 SBOM으로 확인
- **운영 정책**: 릴리스마다 SBOM을 생성해 배포물과 함께 보관

---

## SBOM — 무엇이 들어 있는가 (Software Bill of Materials) (Cont'd)

### SBOM 생성

```bash
# Generate a CycloneDX SBOM for the source tree
syft dir:. -o cyclonedx-json > sbom.cdx.json
```

- **Syft**: 디렉터리·컨테이너 이미지를 분석해 SBOM을 만드는 도구
- **탐지 원리**: 패키지 관리자 파일(`requirements.txt`, `conan.lock` 등)을 읽어 구성요소 식별
- **C·C++ 주의**: `FetchContent`로 받거나 소스를 복사해 넣은 라이브러리는 패키지 정보가 없어 누락될 수 있음
  - 대응: 패키지 관리자 사용 또는 누락 구성요소를 SBOM에 수동 추가

---

## CVE 스캔 (Vulnerability Scanning)

- **CVE**(Common Vulnerabilities and Exposures): 공개된 보안 취약점에 부여하는 고유 식별자
- **CVSS**(Common Vulnerability Scoring System): 취약점 심각도를 0.0~10.0점으로 매기는 체계
  - 7.0~8.9점 `HIGH`, 9.0~10.0점 `CRITICAL`
- **Trivy**: SBOM의 구성요소를 취약점 데이터베이스와 대조하는 스캐너

```yaml
- name: CVE scan (Trivy)
  uses: aquasecurity/trivy-action@ed142fd0673e97e23eac54620cfb913e5ce36c25 # v0.36.0
  with:
    scan-type: sbom
    scan-ref: sbom.cdx.json
    exit-code: "1"
    severity: "HIGH,CRITICAL"
```

- `exit-code: "1"`: 지정한 심각도의 취약점이 있으면 잡을 실패 처리
- **연결**: 이 스캐너 액션 자체도 공급망 공격의 대상이 된 적이 있음 → 액션 고정

---

## 액션 고정 (Pinning Actions)

- **위협**: 태그·브랜치 참조는 저장소 권한을 탈취한 공격자가 다른 커밋으로 옮길 수 있음
- **커밋 해시 고정**: 40자리 커밋 해시로 고정하고 버전은 주석으로 표기

```yaml
# Secure: pinned to an immutable commit hash
uses: aquasecurity/trivy-action@ed142fd0673e97e23eac54620cfb913e5ce36c25 # v0.36.0
# Insecure: a branch can point to a different commit at any time
uses: aquasecurity/trivy-action@master
```

- **재현성**: 같은 커밋에 대해 항상 같은 도구가 실행되므로 검사 결과 재현 가능
- **고정 유지 관리**: Dependabot으로 커밋 해시와 버전 주석을 함께 갱신

---

## 액션 고정 (Pinning Actions) (Cont'd)

### 실제 사고와 고정의 범위

- **2025년 3월**: `tj-actions/changed-files`의 태그가 악성 커밋으로 변경되어 CI 비밀값 노출(CVE-2025-30066)
- **2026년 3월**: `aquasecurity/trivy-action`의 버전 태그 76개가 악성 커밋으로 강제 변경(CVE-2026-33634)
  - 악성 코드가 정상 검사보다 먼저 실행되어 워크플로는 정상 종료처럼 보임
- **고정의 범위**: 커밋 해시로 고정해도 그 액션 내부가 다른 액션을 태그로 참조하면 영향받음
  - 실제로 내부 참조를 고정하기 전의 `trivy-action` 커밋은 해시로 고정해도 피해 대상이었음
- **점검 항목**: 액션 내부 참조와 액션이 내려받는 도구(Trivy 바이너리) 버전도 고정되어 있는지 확인
- **피해 축소**: 잡에 주는 권한과 비밀값을 필요한 최소 범위로 제한

---

## 라이선스 분류 (License Categories)

![center](img/30-license-spectrum.png)

- **소프트웨어 라이선스**: 저작권자가 사용·수정·배포를 허락하는 조건
- **카피레프트(Copyleft)**: 수정본·파생 저작물을 배포할 때 같은 라이선스로 소스 공개를 요구하는 조항
- **약칭**: GPL(GNU General Public License), LGPL(GNU Lesser GPL), AGPL(GNU Affero GPL)

| 분류 | 대표 사례 | 핵심 의무 |
| :--- | :--- | :--- |
| **퍼미시브** | MIT, BSD, Apache-2.0 | 저작권 고지·라이선스 전문 유지 |
| **약한 카피레프트** | LGPL-2.1, LGPL-3.0 | 라이브러리 수정분 공개, 교체 가능성 보장 |
| **강한 카피레프트** | GPL-2.0, GPL-3.0 | 배포 시 결합 저작물 전체 소스 공개 |
| **네트워크 카피레프트** | AGPL-3.0 | 수정본을 네트워크로 제공해도 소스 공개 |

---

## 라이선스 분류 (License Categories) (Cont'd)

### 퍼미시브 라이선스 (Permissive)

- **결합**: 독점 소프트웨어에 결합할 수 있으며 소스 공개 의무 없음
- **고지 의무**: 배포 시 저작권 고지와 라이선스 전문 포함
- **Apache-2.0**: 원본에 `NOTICE` 파일이 있으면 그 내용도 함께 배포

### 약한 카피레프트 (LGPL)

- **동적 링크(`.so`)**: 사용자가 라이브러리를 교체할 수 있으므로 응용 프로그램 소스 공개 의무 없음
- **정적 링크(`.a`)**: 사용자가 수정한 라이브러리로 다시 링크할 수 있도록 응용 프로그램의 오브젝트 파일(`.o`) 등 제공

---

## 카피레프트 (Copyleft)

### 강한 카피레프트 (GPL)

- **적용 시점**: 사내 사용에는 의무가 없고, 외부에 바이너리를 **배포**할 때 적용
- **대응 소스(Corresponding Source)**: 바이너리를 만드는 데 필요한 전체 소스와 빌드·설치 스크립트
- **임베디드 예**: Raspberry Pi OS 이미지를 넣은 장치를 판매하면 Linux 커널(GPL-2.0) 등이 대응 소스 제공 대상

### 네트워크 카피레프트 (AGPL-3.0)

- **제13조(원격 상호작용)**: 수정한 프로그램을 네트워크로 제공하면 바이너리를 배포하지 않아도 소스 제공 의무
- **임베디드 영향**: AGPL 소프트웨어를 수정해 장치의 웹 제어 화면을 만들면 접속 사용자에게 소스 제공 필요

---

## 카피레프트 (Copyleft) (Cont'd)

### GPL-3.0의 설치 정보 조항

- **사용자 제품(User Product)**: 소비자용 장치 등 GPL-3.0 제6조가 정의한 제품
- **설치 정보(Installation Information)**: 사용자가 수정한 버전을 장치에 설치·실행하는 데 필요한 키·절차
- **의무**: GPL-3.0·LGPL-3.0 구성요소를 사용자 제품에 넣어 배포하면 대응 소스와 함께 설치 정보 제공
- **보안 부팅과의 충돌**: 제조사 키로만 부팅되도록 잠그면 수정본 설치가 막혀 이 조항과 충돌할 수 있음
- **대응**: GPL-3.0 구성요소 회피, 소유자가 키를 등록할 수 있는 구조 설계, 법무 검토

---

## 프로젝트 적용: 미니 CCTV (Why It Matters Here)

![h:200 center](img/31-agpl-network.png)

- **대상**: 이 강의의 미니 CCTV(Closed-Circuit Television) 프로젝트가 사용하는 YOLOv8 객체 탐지 모델
  - YOLO(You Only Look Once): 이미지 한 장을 한 번만 처리해 객체 위치와 종류를 함께 예측하는 모델 계열
- **이중 라이선스**: Ultralytics의 YOLOv8은 AGPL-3.0과 유료 Enterprise 라이선스 중 선택
- **배포 시**: AGPL-3.0을 택하면 결합된 프로젝트 소스 공개, 공개할 수 없으면 Enterprise 라이선스 검토
- **웹 제공 시**: YOLOv8을 수정해 영상 분석 결과를 웹으로 제공하면 제13조에 따른 소스 제공 의무 발생 가능
- **모델과 코드**: 가중치 파일과 추론 코드의 라이선스가 다를 수 있으므로 각각 확인

---

## 라이선스 점검 방법 (Checking Licenses)

```bash
# List licenses of installed Python packages (YOLO inference side)
pip-licenses --format=markdown

# Export the SBOM in SPDX format for license review
syft dir:. -o spdx-json > sbom.spdx.json
```

| 점검 항목 | 방법 | 산출물 |
| :--- | :--- | :--- |
| **구성요소 식별** | Syft | `sbom.spdx.json` |
| **라이선스 확인** | 각 구성요소 저장소의 원문 | `LICENSE` 파일 |
| **상용 배포 가능 여부** | 법무 검토 | 준수 체크리스트 |
| **배포 패키지 동봉** | 패키징 스크립트 | `NOTICE`, 라이선스 전문 묶음 |

- `pip-licenses`: 설치된 Python 패키지의 라이선스 목록을 출력하는 도구

---

## 실무 대응 (Practical Compliance)

### 배포 전 점검

- 모든 서드파티 구성요소의 저작권 고지와 라이선스 전문을 배포 패키지에 포함
- Apache-2.0 구성요소의 `NOTICE` 내용 포함
- GPL·AGPL 구성요소는 대응 소스 제공 경로를 마련하거나 상용 라이선스 계약

### 위험 회피

- 설계 초기에 MIT·Apache-2.0 등 퍼미시브 대안을 먼저 검토
- 릴리스 직전에 라이선스 문제를 발견하면 구성요소 교체로 구조 변경이 필요해 비용이 커짐
- 라이선스 해석이 불확실하면 법무 검토를 받음

---

## 아티팩트 구성 (Release Artifact)

- **아티팩트(Artifact)**: 파이프라인이 만들어 배포하는 검증된 결과물 묶음

| 항목 | 역할 |
| :--- | :--- |
| **실행 파일** | 장치에서 실행되는 서비스 본체 |
| **공유 라이브러리(`.so`)** | 실행 파일이 실행 시 불러오는 라이브러리 |
| **공개 헤더(`.h`)** | 다른 개발자가 라이브러리 API를 호출할 때 쓰는 선언 |
| **라이선스·`NOTICE`·SBOM** | 오픈소스 고지 의무 이행, 구성요소 목록 |
| **`CHANGELOG.md`** | 버전별 변경 사항 |
| **체크섬(`SHA256SUMS`)** | 전송 중 파일 손상 확인 |

- **체크섬 검증**: SHA(Secure Hash Algorithm)-256 해시를 비교하는 `sha256sum -c SHA256SUMS`
- **체크섬의 한계**: 체크섬 파일까지 바꿔치기하면 탐지할 수 없으므로 변조 방지에는 전자서명 필요

---

## 버전 표기 (Semantic Versioning)

- **시맨틱 버저닝(SemVer)**: `MAJOR.MINOR.PATCH` 세 숫자로 호환성 변화를 표시하는 규칙
  - **MAJOR**: 하위 호환성을 깨는 변경
  - **MINOR**: 하위 호환성을 유지하는 기능 추가
  - **PATCH**: 하위 호환성을 유지하는 버그 수정
- **ABI**(Application Binary Interface): 컴파일된 바이너리끼리 맞아야 하는 규칙
  - 함수 호출 규약, 심볼 이름, 구조체 메모리 배치
- **API 변경과 ABI 변경**: API 변경은 기존 코드의 재컴파일 실패, ABI 변경은 재컴파일하지 않은 기존 바이너리의 오동작
  - 예: 공개 구조체에 멤버를 추가하면 소스는 그대로 컴파일되지만, 기존 바이너리는 이전 크기를 가정해 메모리 오류 발생
- **예**: `1.4.2` 기준 버그 수정 `1.4.3`, 기능 추가 `1.5.0`, ABI 변경 `2.0.0`

---

## 릴리스 자동화 (Automated Release)

### 태그 자동 생성

- **실행 조건**: `main`에 병합된 커밋에서 `CMakeLists.txt`의 `project(... VERSION ...)` 값이 바뀐 경우

```bash
# Read the project version and create the tag only if it does not exist yet
VERSION=$(grep -oP 'project\(.*VERSION \K[0-9]+\.[0-9]+\.[0-9]+' CMakeLists.txt)
if ! git ls-remote --exit-code --tags origin "refs/tags/v${VERSION}" > /dev/null; then
  git tag "v${VERSION}" && git push origin "v${VERSION}"
fi
```

- **중복 방지**: 같은 버전의 태그가 이미 있으면 생성하지 않아 버전 미변경 시 실패 방지
- **권한**: 태그를 푸시하려면 워크플로에 `permissions: contents: write` 지정
- **트리거 제약**: 기본 `GITHUB_TOKEN`은 태그 푸시로 다른 워크플로를 실행하지 않으므로 후속 작업은 같은 워크플로에 포함

---

## 릴리스 자동화 (Automated Release) (Cont'd)

### 태그 이후 작업

1. **크로스 빌드**: Release 모드로 arm64 바이너리 생성
2. **심볼 분리**: `objcopy --only-keep-debug`로 디버그 심볼(`.debug`)을 따로 저장한 뒤 `strip`으로 제거
3. **패키징**: 실행 파일, 공유 라이브러리, 공개 헤더, `LICENSE`, `NOTICE`, SBOM을 압축
4. **변경 이력**: 직전 태그 이후 커밋으로 `CHANGELOG.md` 생성
5. **릴리스 발행**: GitHub Release를 만들고 패키지와 체크섬 첨부

- **심볼 보관 이유**: 현장 장치에서 수집한 크래시 덤프를 분석할 때 함수 이름·줄 번호 복원에 필요

---

## 타깃 장치 배포 (Deploying to the Target)

```bash
# Copy the cross-compiled binaries to the target device and restart the service
scp build-pi/app build-pi/libsensors.so USER@HOST:/opt/mep/current/
ssh USER@HOST 'sudo systemctl restart mep.service'
```

- **`scp`·`ssh`**: SSH(Secure Shell) 암호화 연결로 파일을 복사하고 원격 명령 실행
- **라이브러리 탐색 문제**: Linux 동적 로더는 실행 파일과 같은 디렉터리의 `.so`를 자동으로 찾지 않음
  - 오류 예: `error while loading shared libraries: libsensors.so`
  - 해결: 링크 시 `-Wl,-rpath,'$ORIGIN'` 옵션으로 실행 파일 위치를 런타임 라이브러리 검색 경로(rpath)에 추가
- **실무 배포 형태**: 파일 복사는 설치 이력이 남지 않으므로 패키지(`.deb`)나 컨테이너 이미지 사용 권장

---

## 서비스 등록 (systemd Service)

- **systemd**: 부팅 시 서비스 자동 시작, 상태 감시, 비정상 종료 시 재시작을 담당하는 시스템 관리자
- **유닛 파일**: 서비스의 실행 방법과 시작 조건을 기술하는 설정 파일

```ini
# /etc/systemd/system/mep.service
[Unit]
Description=MEP Mini CCTV
Wants=network-online.target
After=network-online.target

[Service]
ExecStart=/opt/mep/current/app
Restart=on-failure
RestartSec=2
User=mep
SupplementaryGroups=gpio video

[Install]
WantedBy=multi-user.target
```

---

## 서비스 등록 (systemd Service) (Cont'd)

```bash
# Create a dedicated system account, then enable and start the service
sudo useradd --system --no-create-home mep
sudo systemctl enable --now mep.service

# Follow the service log in real time
journalctl -u mep.service -f
```

- `Wants=`·`After=network-online.target`: 네트워크 설정이 완료된 뒤 서비스 시작
- `Restart=on-failure`: 0이 아닌 종료 코드나 `SIGKILL` 등 시그널로 종료되면 `RestartSec=` 후 재시작
- `User=mep`: root가 아닌 전용 계정으로 실행해 권한 최소화
  - Raspberry Pi OS는 2022년 이후 기본 계정 `pi`를 자동 생성하지 않으므로 계정명을 직접 지정
- `SupplementaryGroups=`: GPIO(`gpio`)·카메라(`video`) 장치 접근에 필요한 그룹 추가
- `enable --now`: 부팅 시 자동 시작 등록과 즉시 시작을 한 번에 수행

---

## 운영과 회복 (Operations and Recovery)

### 배포 후 상태 점검

- **부팅 자동 시작**: 재부팅 후 `systemctl status mep.service`가 `active (running)`인지 확인
- **자동 재시작**: `kill -9`로 프로세스를 강제 종료한 뒤 `journalctl`에서 재시작 기록 확인
- **SD 카드 보호**: `/etc/systemd/journald.conf`의 `SystemMaxUse=`로 로그 용량을 제한해 쓰기 마모 감소
- **자원 감시**: 장시간 실행 시 CPU 부하, 메모리 사용량 증가, 발열을 지속 확인
  - 스로틀링 확인: `vcgencmd get_throttled` 결과가 `throttled=0x0`이면 이상 없음

---

## 운영과 회복 (Operations and Recovery) (Cont'd)

### 롤백 전략 (Rollback Strategy)

- **필요성**: 현장 장치는 물리 접근이 어려우므로 원격에서 직전 안정 버전으로 되돌릴 수 있어야 함
- **버전별 디렉터리**: 버전마다 별도 디렉터리에 설치하고 `current` 링크가 실행할 버전을 가리킴

```bash
# Point "current" to the new release atomically, then restart
sudo ln -sfn /opt/mep/releases/1.4.3 /opt/mep/current.new
sudo mv -T /opt/mep/current.new /opt/mep/current
sudo systemctl restart mep.service
```

- **원자적 교체**: `mv -T`는 링크를 한 번에 바꾸므로 중간 상태가 없음
- **되돌리기**: 같은 절차로 `current`를 이전 버전(`1.4.2`)으로 바꾸고 재시작
- **운영체제 단위 갱신**: A/B 파티션 방식은 부팅 확인 실패 시 이전 파티션으로 복귀 가능(RAUC·SWUpdate·Mender 등)

---

## 참고 자료 (References)

- **GitHub Actions 문서**: [https://docs.github.com/actions](https://docs.github.com/actions)
- **GoogleTest User's Guide**: [https://google.github.io/googletest/](https://google.github.io/googletest/)
- **Semantic Versioning 2.0.0**: [https://semver.org/](https://semver.org/)
- **CVE-2025-30066 (NVD)**: [https://nvd.nist.gov/vuln/detail/CVE-2025-30066](https://nvd.nist.gov/vuln/detail/CVE-2025-30066)
- **GNU General Public License v3.0**: [https://www.gnu.org/licenses/gpl-3.0.html](https://www.gnu.org/licenses/gpl-3.0.html)
- **GNU Affero General Public License v3.0**: [https://www.gnu.org/licenses/agpl-3.0.html](https://www.gnu.org/licenses/agpl-3.0.html)
