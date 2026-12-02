<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## A Tutorial Introduction

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 들어가기에 앞서

### 세부 사항, 규칙, 예외 등은 이 장에서 다루지 않음

- 예제 코드를 통해 C의 핵심 기능을 개괄
  - Variables and constants
  - Arithmetic
  - Control flow
  - Functions
  - The rudiments of input and output
- 다음 내용은 이후 장에서 다룸
  - Pointers, structures, most of C's rich set of operators, several control-flow statements, and the standard library
- 이 장의 예제는 기초 문법만 사용하므로 이후 장의 예제보다 길거나 덜 간결할 수 있음

---

## 프로그램 (Programs)

- CPU가 실행하는 기계어 명령어의 집합
  - 각 명령어는 매우 단순한 연산(extremely primitive)을 수행
  - e.g., adding two numbers, testing if a number is equal to zero
- 아래는 `perf stat`으로 Chrome 실행을 측정한 결과
  - 샌드박스 오류로 약 0.04초 만에 종료된 실행에서도 약 1.1억 개(114,974,046)의 명령어가 실행됨

![center h:340](img/00-chrome.png)

---

## 프로그램 동작 방식

- 프로그램을 실행하면 운영체제의 로더(loader)가 프로그램을 메모리(RAM)에 적재함
  - Loader: the part of an operating system that is responsible for **loading programs and libraries**

![center h:200](img/01-loader-steps.png)

- CPU는 메모리에 적재된 프로그램에 대해 다음 두 과정을 반복
  1. 메모리에서 명령어 하나를 가져옴(fetch cycle)
  2. 가져온 명령어를 실행함(execute cycle, e.g., do the addition)

![center h:150](img/02-cpu-cycle.png)

---

## 프로그램 동작 방식 (Cont'd)

![center h:500](img/03-software-cpu.png)

---

## 프로그램 생성 과정 - 컴파일 (Compilation)

- CPU는 기계어(machine code)만 실행함
- 고급 언어(e.g., C, C++)로 작성된 소스 코드는 CPU가 직접 실행할 수 없음
- **컴파일러: 고급 언어 소스 코드를 기계어 프로그램으로 변환하는 프로그램**

![center h:150](img/04-gcc.png)

### 컴파일 과정

![center](img/05-compile.png)

---

## Getting Started

> **The only way to learn a new programming language is by writing programs in it.**\
> — Brian W. Kernighan, Dennis M. Ritchie, TCPL

---

## Getting Started (Cont'd - 1)

- `Hello, World` 출력 프로그램

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c"

### `#include` 명령(전처리 명령, Preprocessor Instruction)

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c --from 2 --to 2 --no-comment"

- 보통 소스 파일의 맨 위에 위치
- 지정한 헤더 파일의 내용을 그 위치에 포함시킴
  - e.g., `stdio.h`: 표준 입출력(`stdio`: standard input and output) 함수의 선언을 포함

---

## Getting Started (Cont'd - 2)

### `main` 함수

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c --from 6 --to 8 --from 11 --to 11 --from 14 --to 14 --from 17 --to 17 --from 20 --to 20 --no-comment"

- **프로그램의 시작점**이며, 프로그램 실행은 `main` 함수를 호출하는 것을 의미
- 함수 내용은 중괄호(`{`, `}`)로 둘러싸여 있음
- 위의 `main` 함수는 두 문장(statements), 즉 `printf` 문과 `return` 문을 포함
- **문장(statement)의 끝에는 세미콜론(`;`)을 붙임**

---

## Getting Started (Cont'd - 3)

### `return` 문(반환문)

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c --from 17 --to 17 --no-comment"

- 함수를 종료하는 문장
- `main` 함수 종료는 **프로그램의 종료**를 의미
- `return` 다음의 표현식(expression) 값은 함수를 호출한 쪽(caller)으로 전달됨
  - 터미널에서 프로그램을 실행했다면 `main` 함수의 반환값은 셸(shell)로 전달됨

```bash
$ ./hello
Hello, World  # return 0; Terminal will receive it
$ echo $?
0
```

---

## Getting Started (Cont'd - 4)

### `printf` 문

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c --from 11 --to 11 --no-comment"

- `printf` 함수를 호출하는 문장으로, **`stdio.h` 헤더 파일이 필요함**
- 전달인자(argument) `"Hello, World\n"`을 화면(표준 출력)에 출력

### 문자열 (Strings)

- 큰따옴표(`"`)로 감싼 문자의 나열
  - 작은따옴표(`'`)로 감싼 값은 문자 하나를 의미
- 문자열(character string) 또는 문자열 상수(string constant)라고 부름

### 이스케이프 시퀀스 (Escape Sequence)

- 백슬래시(`\`) 뒤에 문자 또는 숫자가 오는 표기
- **소스 코드에서는 두 글자 이상이지만 문자 하나(a character)로 취급**
- 화면에 그대로 표시할 수 없는 문자를 표현(e.g., `'\n'`: 줄바꿈 문자)

---

## Getting Started (Cont'd - 5)

- `printf` 문의 다양한 형태

[//]: # "INCLUDE: ./c/01/src/01_printf.c"

---

## Variables and Arithmetic Expressions

- 화씨 온도를 섭씨 온도로 변환하는 프로그램(공식: $C^\circ = \frac{5}{9} \times (F^\circ - 32)$)

[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c"

---

## Variables and Arithmetic Expressions (Cont'd - 1)

### 주석 (Comments)

- 코드를 읽는 사람에게 프로그램의 구조와 의도를 설명하는 글
- `/*`와 `*/` 사이의 모든 내용은 번역 단계에서 공백 문자 하나로 대체됨
- 공백 문자(a blank, tab, or newline)가 올 수 있는 위치라면 어디든 사용 가능

[//]: # "INCLUDE: ./c/01/src/03_comment.c"

---

## Variables and Arithmetic Expressions (Cont'd - 2)

### 변수 (Variables)

[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c --from 8 --to 8 --from 11 --to 11 --no-comment"

- 프로그램 내에서 데이터를 보관하는 이름 있는 저장 공간
- **모든 변수는 사용하기 전에 선언(declaration)해야 함**
- 변수 선언은 타입(type)과 이름(식별자)으로 구성
- 기본 타입의 종류

```text
char   → character(a single byte)
short  → short integer
int    → integer
long   → long integer
float  → single-precision floating point
double → double-precision floating point
```

---

## Variables and Arithmetic Expressions (Cont'd - 3)

### 대입문 (Assignment Statements)

[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c --from 17 --to 19 --from 22 --to 22 --no-comment"

- 변수에 값을 대입(assignment)하는 문장
- 대입 연산자(`=`)는 오른쪽 값을 왼쪽 변수에 저장

### `while` 반복문

[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c --from 25 --to 25 --from 28 --to 28 --from 31 --to 33 --no-comment"

- 괄호 안의 조건(condition)이 참인 동안 중괄호 안의 문장들을 반복 실행
- 조건이 거짓이 되면 반복문 다음 문장으로 진행

---

## Variables and Arithmetic Expressions (Cont'd - 4)

### 산술 표현식 (Arithmetic Expressions)

[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c --from 28 --to 28 --no-comment"

- 산술 연산자와 피연산자로 이루어진 표현식

| Operator | Description    | Example | Result |
| -------- | -------------- | ------- | ------ |
| `+`      | Addition       | `5 + 3` | `8`    |
| `-`      | Subtraction    | `5 - 3` | `2`    |
| `*`      | Multiplication | `5 * 3` | `15`   |
| `/`      | Division       | `6 / 3` | `2`    |

---

## Variables and Arithmetic Expressions (Cont'd - 5)

### 산술 연산자 사용 시 주의사항

- 화씨 온도를 섭씨 온도로 변환하는 공식

$$C^\circ = \frac{5}{9} \times (F^\circ - 32)$$

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 6 --to 7 --no-comment"

- 2번 문장의 `5 / 9`는 두 피연산자가 모두 **정수**
- **정수 나눗셈에서 소수 부분은 버려지므로 `5 / 9`의 값은 `0`이며, 2번 문장의 `celsius`는 항상 `0`**
- 1번 문장은 곱셈을 먼저 수행하므로 소수 부분 손실이 마지막 나눗셈 한 번으로 줄어듦
- 수식을 산술 표현식으로 옮길 때는 평가 순서와 타입에 따른 결과를 확인해야 함

---

## Variables and Arithmetic Expressions (Cont'd - 6)

### 형식에 따른 출력 (Formatted Output)

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 21 --to 22 --no-comment"

- `printf` 함수의 첫 번째 전달인자는 출력 형식을 지정하는 문자열(형식 문자열, format string)
- 변환 지정자(conversion specification): 형식 문자열 안에서 `%`로 시작하며, 뒤따르는 전달인자를 출력할 형식을 지정
- **변환 지정자의 수·타입과 뒤따르는 전달인자의 수·타입은 일치해야 함**
  - 일치하지 않으면 미정의 동작(undefined behavior, 표준이 결과를 정하지 않은 동작)

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 26 --to 29 --no-comment"

- `%d`는 대응되는 전달인자를 **정수** 값으로 출력
- `%f`는 대응되는 전달인자를 **실수** 값으로 출력

---

## Variables and Arithmetic Expressions (Cont'd - 7)

- 출력 형식이 개선된 화씨 온도를 섭씨 온도로 변환하는 프로그램

[//]: # "INCLUDE: ./c/01/src/04_fahr_cel_table_formatted.c"

---

## Variables and Arithmetic Expressions (Cont'd - 8)

- 실수 값을 사용한 화씨 온도를 섭씨 온도로 변환하는 프로그램
  - 산술 연산의 한 피연산자가 실수이면 **정수 피연산자는 실수로 변환된 뒤 연산됨**

[//]: # "INCLUDE: ./c/01/src/05_fahr_cel_table_floating_point.c"

---

## 프로그램 작성 요령

### 전체 코드가 구조적이어야 함

- 들여쓰기는 프로그램의 논리적 구조를 드러냄
- 들여쓰기, 줄바꿈, 빈칸을 적절히 사용하면 코드를 읽기 쉬워짐
- 컴파일러는 **문법 구조만 해석**하며 들여쓰기와 빈칸은 결과에 영향을 주지 않음
- 가독성을 중시할 것(**프로그램 코드는 사람이 작성하고 읽음**)

### 한 줄에는 하나의 문장만 작성할 것

- 한 줄에 여러 문장을 작성하면 코드의 가독성이 낮아짐

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 38 --to 38 --no-comment"
[//]: # "INCLUDE: ./c/01/src/02_fahr_cel_table.c --from 11 --to 11 --from 14 --to 14 --from 17 --to 19 --no-comment"

---

## 프로그램 작성 요령 (Cont'd)

### 연산자 양 옆에 빈칸 사용

- 연산자와 피연산자 간 관계를 명확히 하여 가독성을 높이기 위함

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 45 --to 46 --no-comment"

### 일관성 (Consistency)을 유지할 것

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 50 --to 58 --no-comment"

---

## The For Statement

- `for` 반복문을 사용한 화씨 온도를 섭씨 온도로 변환하는 프로그램

[//]: # "INCLUDE: ./c/01/src/06_fahr_cel_table_using_for.c"

---

## The For Statement (Cont'd)

### `for` 반복문

```text
for (initialization; condition; updation) {
    body of the loop (statements to be executed)
}
```

- `for` 헤더는 세 개의 표현식 사용
  - 초기화(1번 표현식)는 반복문 시작 시점에 한 번만 실행됨
  - 이후 조건(2번 표현식) → 반복문 본문(loop body) 실행 → 갱신(3번 표현식) 과정을 반복함
  - 조건이 더 이상 만족되지 않을 때 반복문은 종료됨

---

## Symbolic Constants

### 기호 상수 (Symbolic Constants)

- 아래 코드의 `0`, `300`, `20`은 의미를 설명하는 이름 없이 쓰인 상수(magic number)
  - 값의 의미를 코드만으로 알기 어렵고, 값을 바꿀 때 모든 위치를 찾아 고쳐야 함

[//]: # "INCLUDE: ./c/01/src/06_fahr_cel_table_using_for.c --from 9 --to 10 --no-comment"

- `#define` 전처리문으로 상수에 이름을 붙인 것이 기호 상수

```text
#define NAME REPLACEMENT_TEXT
```

- `NAME`: 상수의 의미를 나타내는 이름(관례상 대문자)
- `REPLACEMENT_TEXT`: 이름을 대신할 값
- **전처리기는 소스 코드에서 `NAME`을 만나면 `REPLACEMENT_TEXT`로 치환**
  - 컴파일러는 전처리기가 치환한 결과물을 컴파일함

---

## Symbolic Constants (Cont'd - 1)

- 기호 상수가 추가된 화씨 온도를 섭씨 온도로 변환하는 프로그램

[//]: # "INCLUDE: ./c/01/src/07_fahr_cel_table_using_for_with_macro.c"

---

## Symbolic Constants (Cont'd - 2)

### 기호 상수 사용 시 주의사항

- `#define` 전처리문의 `REPLACEMENT_TEXT` 뒤에 세미콜론을 붙이지 않음
  - 세미콜론까지 치환되어 아래 `for` 문은 `i < 20;`이 되므로 문법 오류 발생

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 65 --to 65 --no-comment"
[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 69 --to 71 --no-comment"
[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 75 --to 77 --no-comment"

---

## Character Input and Output

### 스트림 (Streams)

- 입출력 장치와 프로그램 사이를 오가는 문자의 흐름을 추상화한 인터페이스(interface)
  - 입력 장치(키보드)·파일·출력 장치(모니터)를 모두 같은 방식으로 다룰 수 있음
- C 표준 입출력 라이브러리는 스트림을 기반으로 구현됨

![center h:250](img/06-streams.png)

---

## Character Input and Output (Cont'd - 1)

### 기본적인 표준 라이브러리 문자 입출력 함수

- 표준 라이브러리 입출력 함수는 `stdio.h` 헤더 파일이 필요함

[//]: # "INCLUDE: ./c/01/src/08_getchar_putchar.c --from 6 --to 8 --from 11 --to 11 --no-comment"

#### `getchar` 함수

- 키보드는 데이터 소스(data source)이며, 키를 누르면 문자가 입력 스트림(input stream)에 기록됨
- `getchar` 함수는 입력 스트림에서 문자 하나를 읽어 반환

#### `putchar` 함수

- 모니터는 데이터 싱크(data sink)이며, 출력 스트림(output stream)의 데이터가 모니터에 표시됨
- `putchar` 함수는 전달인자로 받은 문자 하나를 출력 스트림으로 내보냄

---

## Character Input and Output (Cont'd - 2)

### ASCII (American Standard Code for Information Interchange)

- 문자 128개를 `0` ~ `127`의 정수에 대응시킨 문자 인코딩 표준
- 키보드에서 `A`를 입력하면 입력 스트림에 전달되는 값은 `0x41`(`65`)
- 출력 스트림으로 `0x41`(`65`)을 내보내면 모니터에 `A`가 표시됨

![center h:360](img/07-ascii.png)

---

## Character Input and Output (Cont'd - 3)

### 문자 상수 (Character Constants)

- 작은따옴표로 감싼 문자 하나
- 문자 상수의 값은 문자 인코딩(character encoding)에 정의된 정수
  - e.g., ASCII를 사용하는 시스템에서 문자 상수 `'A'`의 값은 `0x41`(`65`)

### 상수 주의사항

- `1` vs `'1'`
  - `1`은 **정수 상수**이며, 정수 값 `1`을 나타냄
  - `'1'`은 **문자 상수**이며, ASCII 정수 값 `0x31`(`49`)을 나타냄
- `'\n'` vs `"\n"`
  - `'\n'`은 **문자 상수**이며, ASCII 정수 값 `0x0A`(`10`)을 나타냄
  - `"\n"`은 `'\n'`과 널 문자(`'\0'`)로 이루어진 **문자열 상수**

---

## Character Input and Output (Cont'd - 4)

- 문자 입출력 함수만으로 구현한 입력 복사 프로그램(입력을 그대로 출력)

[//]: # "INCLUDE: ./c/01/src/09_copy_1st.c"

- `EOF`(end of file): 입력이 끝났음을 알리는 `stdio.h`의 음수 정수 상수
- 리눅스·macOS 터미널에서 줄 맨 앞에서 `Ctrl + D`를 누르면 `getchar`가 `EOF`를 반환
  - Windows에서는 줄 맨 앞에서 `Ctrl + Z` 후 `Enter`

---

## Character Input and Output (Cont'd - 5)

### 관계 연산자 (Relational Operators)

- 두 피연산자의 대소·동등 관계를 비교하는 연산자
- 결과는 `int` 타입이며, 관계가 참이면 `1`, 거짓이면 `0`

| Operator | Description              | Example  |
| -------- | ------------------------ | -------- |
| `==`     | Equal to                 | `a == b` |
| `!=`     | Not equal to             | `a != b` |
| `<`      | Less than                | `a < b`  |
| `>`      | Greater than             | `a > b`  |
| `<=`     | Less than or equal to    | `a <= b` |
| `>=`     | Greater than or equal to | `a >= b` |

#### 관계 연산자 사용 시 주의사항

- 대입 연산자(`=`)와 동등 연산자(`==`)를 혼동하지 말 것
  - `if (c = 0)`은 `c`에 `0`을 대입하며 조건은 항상 거짓

---

## Character Input and Output (Cont'd - 6)

- 개선된 입력 복사 프로그램

[//]: # "INCLUDE: ./c/01/src/10_copy_2nd.c"

---

## Character Input and Output (Cont'd - 7)

### 연산자 우선순위 (Operator Precedence)

- 우선순위: 한 표현식에 연산자가 여럿일 때 피연산자와 먼저 묶이는 순서
- **대입 연산자(`=`)는 관계 연산자(`!=`)보다 우선순위가 낮음**
  - `c = getchar() != EOF`는 `c = (getchar() != EOF)`로 묶임
  - `c`에는 읽은 문자가 아니라 비교 결과(`1` 또는 `0`)가 대입됨
- 괄호로 묶은 부분은 먼저 묶이므로 `(c = getchar()) != EOF`처럼 의도를 명시

---

## Character Input and Output (Cont'd - 8)

### 타입에 따른 값 표현 범위

[//]: # "INCLUDE: ./c/01/src/08_getchar_putchar.c --from 6 --to 8 --no-comment"

- `int` 타입: 정수를 표현하는 타입
- `char` 타입: 문자 하나(1바이트)를 표현하는 타입
- `c`를 `char`가 아닌 `int`로 선언한 이유는 **`getchar`가 `EOF`도 반환하기 때문**
  - `getchar`는 읽은 문자를 `unsigned char` 값으로 반환
    - 8비트 바이트 환경에서 `0` ~ `255`
    - 입력이 끝나면 음수 `EOF`를 반환
  - 반환값은 257가지이므로 256가지 값만 표현하는 `char`로는 `EOF`와 문자를 구별할 수 없음

---

## Character Input and Output (Cont'd - 9)

- 입력된 문자의 개수를 세는 프로그램

[//]: # "INCLUDE: ./c/01/src/11_count_1st.c"

---

## Character Input and Output (Cont'd - 10)

### `++` (증가 연산자, Increment Operator)

- 피연산자 변수의 값을 1 증가시키는 연산자
- `++i`는 `i = i + 1`과 같은 결과

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 84 --to 87 --no-comment"

---

## Character Input and Output (Cont'd - 11)

### `long` 타입

- `int`가 4바이트인 환경에서 `int` 타입은 약 -21억 ~ 21억 범위의 값을 표현
- `long` 타입은 `int` 타입과 **같거나 더 넓은 범위**를 표현
  - NB: Sizes and ranges are **platform-dependent**; the table assumes LP64 (64-bit Linux, macOS)
- `printf`로 `long` 타입 값을 출력할 때는 변환 지정자 `%ld` 사용

| Data type | Size (bytes) | Minimum value              | Maximum value             |
| --------- | ------------ | -------------------------- | ------------------------- |
| `char`    | 1            | -128                       | 127                       |
| `short`   | 2            | -32,768                    | 32,767                    |
| `int`     | 4            | -2,147,483,648             | 2,147,483,647             |
| `long`    | 8            | -9,223,372,036,854,775,808 | 9,223,372,036,854,775,807 |

---

## Character Input and Output (Cont'd - 12)

- 개선된 문자 세기

[//]: # "INCLUDE: ./c/01/src/12_count_2nd.c"

---

## Character Input and Output (Cont'd - 13)

### `double` 타입

- `float` 타입처럼 실수를 표현하는 타입이며 `float`보다 정밀도가 높음
- `long` 타입의 최댓값보다 큰 값도 표현할 수 있음
  - **유효 숫자(약 15~16자리)를 넘는 정수는 정확히 표현되지 않음**
- `printf`로 `double` 타입 값을 출력할 때는 변환 지정자 `%f` 사용
  - `%.0f`: 소수점 이하를 출력하지 않음

| Data type | Size (bytes) | Precision (decimal digits) | Representable range                  |
| --------- | ------------ | -------------------------- | ------------------------------------ |
| `float`   | 4            | About 6~7                  | ±1.17549 × 10⁻³⁸ ~ ±3.40282 × 10³⁸   |
| `double`  | 8            | About 15~16                | ±2.22507 × 10⁻³⁰⁸ ~ ±1.79769 × 10³⁰⁸ |

---

## Character Input and Output (Cont'd - 14)

- 입력된 줄의 개수를 세는 프로그램
  - 각 줄은 `'\n'`으로 끝나므로 `'\n'`의 개수가 줄의 개수

[//]: # "INCLUDE: ./c/01/src/13_count_line.c"

---

## Character Input and Output (Cont'd - 15)

- 줄의 수, 단어의 수, 문자의 수를 세는 프로그램

[//]: # "INCLUDE: ./c/01/src/14_count_improved.c --to 11 --from 13 --to 13"

---

## Character Input and Output (Cont'd - 16)

[//]: # "INCLUDE: ./c/01/src/14_count_improved.c --from 15 --to 18 --from 20 --to 25 --from 27"

---

## Character Input and Output (Cont'd - 17)

### 조건문 (`if` 문)

- 괄호 안의 조건이 참(`0`이 아닌 값)이면 본문 실행

### 연산자의 결합 방향 (Operator Associativity)

[//]: # "INCLUDE: ./c/01/src/14_count_improved.c --from 13 --to 13 --no-comment"

- 결합 방향: 우선순위가 같은 연산자가 이어질 때 피연산자와 묶이는 방향
- 대입 연산자(`=`)는 **오른쪽에서 왼쪽으로 결합**
- `nl = nw = nc = 0;` 문장은 아래와 같이 묶임

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 97 --to 99 --no-comment"

---

## Character Input and Output (Cont'd - 18)

### 논리 연산자 (Logical Operators)

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 103 --to 105 --no-comment"

- `&&`는 논리곱(logical AND), `||`는 논리합(logical OR)
- 논리 연산자는 **왼쪽에서 오른쪽으로 결합**하며 왼쪽 피연산자부터 평가
- 단락 평가(SCE, short-circuit evaluation): 왼쪽 피연산자만으로 결과가 정해지면 오른쪽 피연산자를 평가하지 않음
  - e.g., 위 코드에서 `c == ' '`가 참이면 나머지 비교는 수행하지 않음

---

## Character Input and Output (Cont'd - 19)

### `else` 문

[//]: # "INCLUDE: ./c/01/src/14_count_improved.c --from 20 --to 25 --no-comment"

- `if` 문의 조건이 참이면 `if`의 본문을, 거짓이면 `else`의 본문을 실행
  - `else`가 없고 조건이 거짓이면 아무것도 실행하지 않음
- 위 `else if` 형태는 아래 중첩 형태와 같은 의미

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 112 --to 118 --no-comment"

---

## Arrays

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 125 --to 125 --no-comment"

- 배열: 같은 타입의 원소(element)를 연속으로 나열한 객체
- **같은 용도의 변수 여러 개를 하나의 이름으로 선언할 수 있음**
- 배열 선언 형식은 `TYPE NAME[SIZE]`
  - `TYPE` 타입 원소 `SIZE`개를 갖는 배열 `NAME` 선언

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 129 --to 129 --no-comment"

- 배열 원소 접근 형식은 `NAME[INDEX]`
  - `SIZE` 크기로 선언했다면 **유효한 인덱스 범위는 `0` ~ `SIZE - 1`**
  - 범위를 벗어난 인덱스로 접근하면 미정의 동작

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 133 --to 136 --no-comment"

---

## Arrays (Cont'd - 1)

- 숫자 문자, 공백 문자, 그 외 문자의 개수를 세는 프로그램

[//]: # "INCLUDE: ./c/01/src/15_array.c --to 12 --from 14 --to 15 --from 17 --to 21"

---

## Arrays (Cont'd - 2)

[//]: # "INCLUDE: ./c/01/src/15_array.c --from 23"

---

## Arrays (Cont'd - 3)

### ASCII 성질을 활용한 기술들

[//]: # "INCLUDE: ./c/01/src/15_array.c --from 14 --to 15 --no-comment"

- 숫자 문자 `'0'` ~ `'9'`의 값은 **연속된 정수**(C 표준이 모든 문자 인코딩에 보장)
  - ASCII에서 `'0'`은 `0x30`(`48`), `'1'`은 `0x31`(`49`), ..., `'9'`는 `0x39`(`57`)
- `c >= '0' && c <= '9'` 표현식은 변수 `c`가 숫자 문자인지 판별
- `c - '0'` 표현식은 숫자 문자를 그 숫자 값(`0` ~ `9`)으로 바꿔 인덱스로 사용
  - 인덱스 0: 숫자 문자 `'0'`의 빈도
  - 인덱스 1: 숫자 문자 `'1'`의 빈도
  - ...
  - 인덱스 9: 숫자 문자 `'9'`의 빈도

---

## Functions

- 함수: 하나의 작업을 수행하는 문장들을 이름 붙여 묶은 단위
- 반복해 쓰는 문장이나 밀접하게 연관된 문장을 함수로 분리하면 프로그램이 **구조화**되고 읽기 쉬워짐
- 함수로 분리한 작업은 호출만으로 **재사용**할 수 있음
- 지금까지 사용한 함수: `printf`, `putchar`, `getchar`

### 함수의 정의

- 필요한 함수를 직접 정의할 수 있음
- 함수 정의 형식은 `RETURN_TYPE FUNCTION_NAME(PARAMETERS) { STATEMENTS }`
  - `RETURN_TYPE`: 반환 타입, 함수가 끝날 때 돌려주는 값의 타입
    - 값을 반환하지 않으면 `void`
  - `FUNCTION_NAME`: 함수의 이름, 호출할 때 사용
  - `PARAMETERS`: 매개변수 목록, 호출 시 전달인자 값을 받는 변수
    - 매개변수가 없으면 `void`

---

## Functions (Cont'd - 1)

- ${m}^{n}$을 계산하는 `power` 함수

[//]: # "INCLUDE: ./c/01/src/16_power.c --to 2 --from 4 --to 4 --from 6 --to 12 --from 14 --to 14 --from 21 --to 23"

---

## Functions (Cont'd - 2)

[//]: # "INCLUDE: ./c/01/src/16_power.c --from 25"

---

## Functions (Cont'd - 3)

### 함수 선언 (Function Declarations)

[//]: # "INCLUDE: ./c/01/src/16_power.c --from 4 --to 4 --no-comment"

- 본문 없이 반환 타입, 이름, 매개변수 타입만 적은 선언
  - 함수 원형(function prototype)이라고도 함
- 컴파일러는 소스 코드를 위에서 아래로 차례로 해석하므로, 함수 정의보다 앞선 호출을 위해 선언이 필요
  - 선언이 알려 주는 정보: `power`는 함수, `int` 전달인자 두 개 필요, `int` 값 반환
  - 선언 없이 호출하면 C89 컴파일러는 `int`를 반환하는 함수로 가정하고 전달인자 검사를 하지 않음(4장에서 설명)
- **선언의 매개변수 이름은 정의의 매개변수 이름과 달라도 됨**
  - 컴파일러에 필요한 정보는 이름이 아니라 **매개변수의 개수와 각 매개변수의 타입**
- 선언과 정의의 반환 타입, 이름, 매개변수 타입은 일치해야 함

---

## Functions (Cont'd - 4)

### 지역 변수 (Local Variables)

[//]: # "INCLUDE: ./c/01/src/_snippet.c --from 146 --to 156 --no-comment"

- 지역 변수: 함수 안에서 선언한 변수
- 두 함수(`main`, `power`)는 각각 지역 변수 `i`를 선언
- 지역 변수는 선언한 함수 안에서만 사용할 수 있음
- `main` 함수의 `i`와 `power` 함수의 `i`는 **이름이 같지만 서로 다른 변수**

---

## Functions (Cont'd - 5)

### 함수의 반환값

[//]: # "INCLUDE: ./c/01/src/16_power.c --from 4 --to 4 --no-comment"
[//]: # "INCLUDE: ./c/01/src/16_power.c --from 14 --to 14 --no-comment"

- `power` 함수의 반환 타입은 `int`
- `printf`의 세 `%d`는 차례로 `i`, `power(2, i)`의 반환값, `power(-3, i)`의 반환값을 출력
  - 함수 호출 표현식의 값은 그 함수의 반환값
- 반환값은 아래와 같이 사용하지 않고 버릴 수도 있음

[//]: # "INCLUDE: ./c/01/src/16_power.c --from 18 --to 18 --no-comment"

---

## Arguments — Call by Value

- 값에 의한 전달(call by value): 함수 호출 시 전달인자의 **값이 복사**되어 매개변수에 저장됨
  - 매개변수는 호출된 함수의 지역 변수이므로, 매개변수를 바꿔도 호출한 쪽의 변수는 바뀌지 않음
- C의 모든 함수 전달인자는 값으로 전달됨
- 아래 `power`는 매개변수 `n`을 반복 횟수로 직접 감소시키며, `main`의 `n`은 그대로 `3`

[//]: # "INCLUDE: ./c/01/src/17_power_call_by_value.c --to 14"

---

## Arguments — Call by Value (Cont'd)

[//]: # "INCLUDE: ./c/01/src/17_power_call_by_value.c --from 16"

- 호출한 쪽의 변수를 함수가 바꿔야 할 때는 변수의 포인터를 전달함(5장에서 설명)
- 배열을 전달인자로 넘기면 배열 전체가 복사되지 않고 첫 원소의 위치가 전달됨(Character Arrays에서 사용)

---

## Character Arrays

[//]: # "INCLUDE: ./c/01/src/18_char_array.c"

- 문자 배열: `char` 타입 원소로 이루어진 배열
- `char` 타입 배열에 **문자열**을 저장할 수 있음

---

## Character Arrays (Cont'd - 1)

- 배열에 저장한 문자열의 끝에는 널 문자(`'\0'`)가 있어야 함
  - **널 문자: 문자열의 끝을 나타내는 문자**이며 정수 값은 `0`
  - **길이가 5인 문자열을 저장하려면 배열 크기가 6 이상이어야 함**
- 배열을 문자열 상수로 초기화하면 끝에 널 문자가 자동으로 저장됨
  - 남는 원소(`arr1[6]` ~ `arr1[99]`)는 `0`(`'\0'`)으로 채워짐
- `printf`의 변환 지정자 `%s`는 널 문자 직전까지의 문자열을 출력

| Index     | 0     | 1     | 2     | 3     | 4     | 5      | ... | 99     |
| --------- | ----- | ----- | ----- | ----- | ----- | ------ | --- | ------ |
| **Value** | `'H'` | `'e'` | `'l'` | `'l'` | `'o'` | `'\0'` | ... | `'\0'` |

---

## Character Arrays (Cont'd - 2)

- 함수에 `char` 타입 배열을 전달하는 프로그램

[//]: # "INCLUDE: ./c/01/src/19_char_array_example.c"

---

## Character Arrays (Cont'd - 3)

- 입력된 줄 중 가장 긴 줄을 출력하는 프로그램

[//]: # "INCLUDE: ./c/01/src/20_print_longest.c --to 16"

---

## Character Arrays (Cont'd - 4)

[//]: # "INCLUDE: ./c/01/src/20_print_longest.c --from 17 --to 27"

---

## Character Arrays (Cont'd - 5)

[//]: # "INCLUDE: ./c/01/src/20_print_longest.c --from 29 --to 43"

---

## Character Arrays (Cont'd - 6)

[//]: # "INCLUDE: ./c/01/src/20_print_longest.c --from 45"

---

## External Variables and Scope

### 지역 변수

- 함수 안에서 선언한 변수
  - 선언한 함수 안에서만 사용 가능
- 함수가 호출될 때 생성되고 함수가 끝나면 소멸되므로 자동 변수(automatic variable)라고도 함
  - **함수가 끝나면 지역 변수의 값은 사라짐**
- 초기화하지 않은 자동 변수는 **불확정 값**(indeterminate value)을 가짐

### 외부 변수

- 모든 함수의 바깥에서 정의한 변수
  - 여러 함수가 함께 사용 가능
- 여러 함수가 같은 데이터를 주고받는다면 외부 변수로 전달인자 목록을 줄일 수 있음
  - 함수 안에서 `extern` 키워드로 외부 변수를 선언하면 그 함수에서 사용 가능
- 프로그램 실행 시 생성되고 프로그램 종료 시 소멸
  - **값이 프로그램 종료 시까지 유지됨**
- 초기화자가 없으면 **`0`으로 초기화됨**
- 외부 변수의 정의는 프로그램 전체에서 한 번만 가능
  - `extern` 선언은 여러 번 작성 가능

---

## External Variables and Scope (Cont'd - 1)

- 외부 변수를 사용해 가장 긴 줄을 출력하는 프로그램

[//]: # "INCLUDE: ./c/01/src/21_print_longest_with_external_variable.c --to 19"

---

## External Variables and Scope (Cont'd - 2)

[//]: # "INCLUDE: ./c/01/src/21_print_longest_with_external_variable.c --from 20 --to 30"

---

## External Variables and Scope (Cont'd - 3)

[//]: # "INCLUDE: ./c/01/src/21_print_longest_with_external_variable.c --from 32 --to 47"

---

## External Variables and Scope (Cont'd - 4)

[//]: # "INCLUDE: ./c/01/src/21_print_longest_with_external_variable.c --from 49"

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §1 — "A Tutorial Introduction"
- **perf-stat(1) Linux manual page**: [https://man7.org/linux/man-pages/man1/perf-stat.1.html](https://man7.org/linux/man-pages/man1/perf-stat.1.html)
