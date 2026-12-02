<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Input and Output

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Standard Input and Output

- 입출력은 C 언어 자체가 아니라 표준 라이브러리가 제공함
  - 텍스트 스트림(text stream): 줄바꿈 문자로 끝나는 줄들로 나뉜 문자의 흐름
- 입출력 함수를 사용하는 소스 파일은 `#include <stdio.h>`로 선언을 포함함

![center h:190](img/00-stdio.png)

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 2 --to 9 --no-comment"

---

## Redirection Operators: `<`, `>`, `|`

```text
prog <infile
```

- `<`
  - **표준 입력을 키보드 대신 파일 `infile`로 연결**하여 `getchar` 등이 파일 내용을 읽음
  - `<infile`은 셸이 처리하므로 `argv`에 포함되지 않음

```text
otherprog | prog
```

- `|`
  - 두 프로그램을 함께 실행하며 `otherprog`의 표준 출력을 `prog`의 표준 입력으로 연결(pipe)

```text
prog >outfile
```

- `>`
  - **표준 출력을 화면 대신 파일 `outfile`로 연결**하여 `putchar`, `printf` 등의 출력이 파일에 저장됨
  - `>outfile`도 셸이 처리하므로 `argv`에 포함되지 않음

---

## Redirection Operators: `<`, `>`, `|` (Cont'd - 1)

- `otherprog.c`: 입력을 그대로 출력

[//]: # "INCLUDE: ./c/07/src/00_otherprog.c"

---

## Redirection Operators: `<`, `>`, `|` (Cont'd - 2)

- `prog.c`: 입력을 대문자로 바꿔 출력

[//]: # "INCLUDE: ./c/07/src/01_prog.c"

---

## Redirection Operators: `<`, `>`, `|` (Cont'd - 3)

![center](img/01-pipe.png)

```bash
# Create `in` with sample text and verify its contents
echo "Hello, World" > in
cat in

# Create an empty file named `out` and confirm it's empty
touch out
cat out

# Compile both programs, run them with input/output redirection and a pipe
gcc otherprog.c -o otherprog
gcc prog.c -o prog
./otherprog <in | ./prog >out

# Display the contents of `out` after processing
cat out
```

---

## Formatted Output — Printf

### `int printf(const char *format, ...)`

- 전달인자를 `format`에 따라 문자로 변환해 표준 출력으로 출력
- 출력한 문자 수를 반환(오류 시 음수)

[//]: # "INCLUDE: ./c/07/src/02_printf.c"

---

## Formatted Output — Printf (Cont'd - 1)

### 형식 문자열 (Format String)

- 형식 문자열 `format`의 두 구성 요소
  1. 일반 문자(ordinary characters): 출력 스트림으로 그대로 복사됨
  2. 변환 지정자(conversion specifications): 출력 스트림으로 구문에 맞게 변환 후 복사됨

### 변환 지정자 (Conversion Specifications) 구문

- 각 변환 지정자는 `%`로 시작하고 변환 문자(conversion character, specifier)로 끝남
- `%`와 변환 문자 사이에 다음 요소가 **이 순서대로** 올 수 있음

```text
%[flags][width][.precision][length]specifier
```

---

## Formatted Output — Printf (Cont'd - 2)

### 변환 지정자의 구성 요소

- `[flags]`
  - `-` (하이픈, hyphen) 입력 시 출력 칸을 왼쪽 정렬(기본 값은 오른쪽 정렬)

- `[width]`
  - 숫자 입력 시 출력 칸의 최소 너비 설정(기본 값은 출력될 문자 수에 맞게 너비 설정)
  - `*` 기호 입력 시 출력 칸의 최소 너비를 정수 타입 전달인자의 값으로 설정

- `[.precision]`
  - 숫자(`precision`) 입력 시 지정자에 따라 정밀도 설정:
    1. 문자열(e.g., `%.5s`): 출력할 최대 문자 수 지정
    2. 부동소수점(e.g., `%.5f`): 소수점 이하 자릿수 지정(기본 값은 6자리)
    3. 정수(e.g., `%.5d`): 출력 칸에 출력될 숫자의 최소 개수(부족한 자리는 0으로 채움)

- `[length]`
  - 전달인자의 크기 지정: `h`(e.g., `%hd`)는 `short`, `l`(e.g., `%ld`)은 `long`, `L`(e.g., `%Lf`)은 `long double`

---

## Formatted Output — Printf (Cont'd - 3)

![h:540 center](img/02-printf.png)

---

## Formatted Output — Printf (Cont'd - 4)

### 정수 타입 변환 지정자 예시 1

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 17 --to 35 --no-comment"

---

## Formatted Output — Printf (Cont'd - 5)

### 정수 타입 변환 지정자 예시 2

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 42 --to 55 --no-comment"

---

## Formatted Output — Printf (Cont'd - 6)

### 부동소수점 변환 지정자 예시 1

- **소수점, 지수 표기(`e+`, `E+`) 등 출력되는 모든 문자가 너비에 포함됨**
- 변환 문자 `f`, `e`, `E`의 정밀도는 소수점 아래 자리를 의미하며, 기본 정밀도는 6
- 변환 문자 `g`, `G`의 정밀도는 **전체 유효 숫자**(significant digits)를 의미하며, 기본 정밀도는 6
  - e.g., `1.234E+00`의 유효 숫자는 4개(`1`, `2`, `3`, `4`)
- 변환 문자 `g`, `G`는 소수 부분 끝의 0과 불필요한 소수점을 출력하지 않음

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 62 --to 72 --no-comment"

---

## Formatted Output — Printf (Cont'd - 7)

### 부동소수점 변환 지정자 예시 2

```text
if (exponent < -4 || exponent >= precision)
    %g (%G) → use exponential format %e (%E)
else
    %g (%G) → use fixed-point format %f
```

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 79 --to 91 --no-comment"

---

## Formatted Output — Printf (Cont'd - 8)

### 문자열 및 기타 변환 지정자 예시

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 98 --to 110 --no-comment"

---

## Formatted Output — Printf (Cont'd - 9)

### `printf` 함수 사용 시 주의점

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 117 --to 120 --no-comment"

- `printf`는 형식 문자열만 보고 뒤따르는 전달인자의 개수와 타입을 판단함
- 형식 문자열과 전달인자의 개수·타입이 맞지 않으면 **미정의 동작**
- 사용자 입력처럼 `%`가 들어 있을 수 있는 문자열은 형식 문자열로 쓰지 말고 `printf("%s", s)`로 출력

---

## Formatted Output — Printf (Cont'd - 10)

### `int sprintf(char *string, const char *format, ...)`

- `printf`의 출력은 표준 출력으로 전달됨
- `sprintf`의 출력은 `char` 배열 `string`에 저장되며 끝에 `'\0'`이 붙음
  - 반환값은 저장한 문자 수(`'\0'` 제외)
- `string`은 결과를 담을 **충분한 크기**여야 함(넘치면 미정의 동작)

[//]: # "INCLUDE: ./c/07/src/03_sprintf.c"

---

## Variable-Length Argument Lists

### 가변 전달인자 함수의 선언

- `printf`의 선언: `int printf(const char *format, ...)`
- 매개변수 목록 끝의 `...`: 그 위치의 전달인자 개수와 타입이 호출마다 **달라질 수 있음**
  - `...` 앞에는 이름 있는 매개변수가 하나 이상 있어야 함
- `...`에 해당하는 전달인자에는 기본 전달인자 승격(2장)이 적용됨
  - `char`, `short` → `int`, `float` → `double`
  - 따라서 `va_arg`에 `char`, `short`, `float`를 지정하면 안 됨

### 표준 헤더 `stdarg.h`

- 가변 전달인자를 차례로 읽는 타입과 매크로를 정의한 헤더
- `va_list`: 이름 없는 전달인자를 차례로 가리키는 데 필요한 정보를 담는 타입
- `va_start(ap, last)`: `ap`가 **첫 번째 이름 없는 전달인자를 가리키도록 초기화**
  - `last`는 마지막 이름 있는 매개변수이며, `ap`를 사용하기 전에 반드시 호출
- `va_arg(ap, type)`: `ap`가 가리키는 전달인자를 `type`으로 읽고 `ap`를 다음 전달인자로 이동
- `va_end(ap)`: `ap` 정리(cleanup)
  - 함수가 반환하기 전에 반드시 호출해야 하며, 호출하지 않으면 미정의 동작

---

## Variable-Length Argument Lists (Cont'd - 1)

- `printf`의 축약판 `minprintf`: `%d`, `%f`, `%s`만 처리하는 가변 전달인자 함수

[//]: # "INCLUDE: ./c/07/src/04_minprintf.c --to 18"

---

## Variable-Length Argument Lists (Cont'd - 2)

[//]: # "INCLUDE: ./c/07/src/04_minprintf.c --from 19"

---

## Formatted Input — Scanf

### `int scanf(const char *format, ...)`

- `printf`에 대응하는 형식화된 입력 함수
- 표준 입력에서 문자를 읽어 `format`에 따라 변환한 뒤 전달인자가 가리키는 객체에 저장
  - `format` 뒤의 전달인자는 **반드시 포인터**(e.g., `&a`)
  - 포인터가 아닌 값을 넘겨도 컴파일 오류는 없으며(GCC `-Wall`은 경고), **실행 시 미정의 동작**
- 형식 문자열을 끝까지 처리하거나(exhausts) 입력이 형식과 맞지 않으면 멈춤
- 값을 저장한 변환의 개수를 반환
- 첫 변환 전에 입력이 끝나면 `EOF` 반환

[//]: # "INCLUDE: ./c/07/src/05_scanf.c"

---

## Formatted Input — Scanf (Cont'd - 1)

### 형식 문자열

- `format`의 세 구성 요소
  1. 공백 문자(blanks or tabs): 입력 스트림에서 다음 공백이 아닌 문자 또는 입력의 끝까지 건너뜀
  2. 일반 문자: 입력 스트림의 다음 문자와 **정확히 일치**해야 함
  3. 변환 지정자: 입력 스트림으로부터 구문에 맞게 읽어옴

### 변환 지정자 구문

```text
%[*][width][length]specifier
```

- `[*]`
  - 입력 스트림으로부터 값을 읽되 무시함
- `[width]`
  - 입력 스트림으로부터 읽어올 문자 수 설정
- `[length]`
  - 입력 스트림으로부터 읽어온 결과를 변환할 때의 타입 크기 지정

---

## Formatted Input — Scanf (Cont'd - 2)

![h:540 center](img/03-scanf.png)

---

## Formatted Input — Scanf (Cont'd - 3)

### 정수 타입 변환 지정자 예시

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 127 --to 144 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 4)

### 부동소수점 변환 지정자 예시

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 151 --to 163 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 5)

### ANSI C (C89) §4.9.6.2 — "The fscanf Function"

> A directive composed of white-space character(s) is executed by reading input up to the first non-white-space character (which remains unread), or until no more characters can be read.

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 170 --to 177 --no-comment"

- `%c`는 공백 문자를 건너뛰지 않으므로, 앞 입력의 공백이 남아 있으면 그 공백을 읽음

---

## Formatted Input — Scanf (Cont'd - 6)

### 표준 입력에 포함된 공백 처리 방법 1

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 184 --to 191 --no-comment"

- **형식 문자열의 공백으로 입력의 공백을 소비하는 방법**
- 입력에 포함된 공백의 개수와 관계없이 동작

---

## Formatted Input — Scanf (Cont'd - 7)

### 표준 입력에 포함된 공백 처리 방법 2

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 198 --to 206 --no-comment"

- 공백 수만큼 `getchar`를 호출해 공백을 소비하는 방법
  - 공백 개수가 정해져 있을 때만 동작

---

## Formatted Input — Scanf (Cont'd - 8)

### 형식 문자열 내 일반 문자 사용 예

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 213 --to 217 --no-comment"

- 형식 문자열의 일반 문자(`/`)가 입력의 문자와 **일치**하면 그 문자를 소비하고 계속 진행

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 221 --to 223 --no-comment"

- 입력의 문자가 형식 문자열과 다르면 즉시 읽기를 멈춤
  - 나머지 변수에는 값이 저장되지 않으며, 일치하지 않은 문자는 입력에 남음

---

## Formatted Input — Scanf (Cont'd - 9)

### 변환 지정자의 활용 1 - 억제 문자와 폭

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 230 --to 239 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 10)

### 변환 지정자의 활용 2 - 길이

- 정수 타입 변환 문자와 길이가 같이 사용된 경우:
  1. `h`: 입력 스트림으로부터 읽어온 결과를 `short` 타입으로 변환
  2. `l`: 입력 스트림으로부터 읽어온 결과를 `long` 타입으로 변환
- 부동소수점 변환 문자와 길이가 같이 사용된 경우:
  1. `l`: 입력 스트림으로부터 읽어온 결과를 `double` 타입으로 변환
  2. `L`: 입력 스트림으로부터 읽어온 결과를 `long double` 타입으로 변환

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 246 --to 256 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 11)

### `scanf` 함수가 중단되는 경우

- 변환에 실패한 문자는 입력에 그대로 남아 다음 입력 함수가 읽음

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 263 --to 274 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 12)

### `scanf` 반환값에 따른 처리

[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 281 --to 285 --no-comment"
[//]: # "INCLUDE: ./c/07/src/_snippet.c --from 289 --to 293 --no-comment"

---

## Formatted Input — Scanf (Cont'd - 13)

### `int sscanf(const char *string, const char *format, ...)`

- `scanf`는 표준 입력에서 읽음
- `sscanf`는 문자열 `string`에서 읽음

[//]: # "INCLUDE: ./c/07/src/06_sscanf.c"

---

## Formatted Input — Scanf (Cont'd - 14)

- `sscanf` 활용: 한 줄을 먼저 읽은 뒤 여러 형식으로 차례로 해석해 보기
  - 해석에 실패해도 줄을 다시 읽을 필요가 없음

[//]: # "INCLUDE: ./c/07/src/07_sscanf_format.c"

---

## File Access

- 표준 입력과 표준 출력은 프로그램 시작 시 이미 열려 있음
- 그 외의 파일은 프로그램이 직접 열고(`fopen`) 닫아야(`fclose`) 함
- 파일 관련 함수와 매크로의 선언은 `stdio.h`에 있음

### `FILE` 타입

```c
FILE *fp;
```

- `FILE`: 스트림(stream)의 상태를 담는 `stdio.h`의 타입(보통 구조체)
  - 프로그램은 `FILE *`(파일 포인터)로만 다루며 내부 멤버에 직접 접근하지 않음
- 담고 있는 정보의 예
  - 버퍼 객체의 포인터
  - 버퍼 내 현재 가리키고 있는 문자 위치
  - 파일이 읽기 모드인지 쓰기 모드인지, 오류 발생 여부 또는 파일의 끝(`EOF`)에 도달했는지 등의 정보

---

## File Access (Cont'd - 1)

### `FILE *fopen(const char *name, const char *mode)`

- 파일을 열어 스트림과 연결하는 함수
  - `name`: 파일 경로
  - `mode`: 접근 방식(읽기, 쓰기, 덧붙이기)
- 성공하면 스트림을 가리키는 `FILE *`(파일 포인터)를 반환
- 실패하면 `NULL`을 반환하며, 원인의 예
  - 파일이 존재하지 않음(`"r"` 모드)
  - 파일에 대한 권한이 없음
  - 메모리 부족 등 시스템 문제

---

## File Access (Cont'd - 2)

### 파일 모드 문자열

- `mode` 인자의 값에 따라 파일을 접근하는 방식이 결정됨

| Mode  | Meaning    | If file **does not exist** | If file **exists**                                   |
| :---: | :--------- | :------------------------- | :--------------------------------------------------- |
| `"r"` | **Read**   | **Returns `NULL`** (Error) | Opens the file for reading                           |
| `"w"` | **Write**  | **Creates** a new file     | **Overwrites** the file (Existing content deleted)   |
| `"a"` | **Append** | **Creates** a new file     | **Appends** to the file (Existing content preserved) |

#### 바이너리 파일 모드 문자열

- Windows 등 일부 운영체제는 텍스트 파일과 바이너리 파일을 구분
  - 모드 문자열 뒤에 `b`를 추가로 표현(e.g., `"rb"`, `"wb"`, `"ab"`)
- 유닉스 및 리눅스 계열 운영체제는 구분하지 않음
  - 모드 문자열 뒤에 `b` 표현 불필요

---

## File Access (Cont'd - 3)

### 기본 제공 스트림

> When a program begins execution, the three streams `stdin`, `stdout`, and `stderr` are already open.

- 프로그램이 시작될 때 세 스트림이 이미 열려 있음
  - 표준 입력(`stdin`, 보통 키보드), 표준 출력(`stdout`, 보통 화면), 표준 오류(`stderr`, 보통 화면)
- `stdin`, `stdout`, `stderr`은 `stdio.h`에 정의된 `FILE *` 타입의 표현식(매크로)
- 표준 입력과 표준 출력은 재지정·파이프로 바꿀 수 있으며, 표준 오류는 `>`나 `|`로 표준 출력을 바꿔도 화면에 그대로 출력됨

![center](img/04-streams.png)

---

## File Access (Cont'd - 4)

### 파일 조작 함수

- `fopen`이 반환한 파일 포인터(`fp`)를 전달인자로 받는 함수
- 파일 조작 함수가 실패하는 경우의 예
  1. 장치 오류로 읽기 또는 쓰기 실패
  2. `fopen` 이후 파일의 권한이나 상태가 바뀜
  3. 디스크 공간 등 시스템 자원 부족
  4. 네트워크 파일 시스템의 연결이 끊김

### `int getc(FILE *fp)`

- 스트림 `fp`에서 문자 하나를 읽어 반환하며, 파일 끝이거나 오류가 나면 `EOF` 반환
- `getchar()`는 `getc(stdin)`과 같음

### `int putc(int c, FILE *fp)`

- 문자 `c`를 스트림 `fp`에 쓰고 그 문자를 반환하며, 오류가 나면 `EOF` 반환
- `putchar(c)`는 `putc(c, stdout)`과 같음

---

## File Access (Cont'd - 5)

### `int fprintf(FILE *fp, const char *format, ...)`

- `printf`와 같으나 출력 대상이 스트림 `fp`
- `printf(...)`는 `fprintf(stdout, ...)`과 같음

### `int fscanf(FILE *fp, const char *format, ...)`

- `scanf`와 같으나 입력 대상이 스트림 `fp`
- `scanf(...)`는 `fscanf(stdin, ...)`과 같음

### `int fclose(FILE *fp)`

- `fopen`의 반대: 스트림과 파일의 연결을 끊음(close)
- 출력 버퍼에 남은 데이터를 파일에 기록(flush)한 뒤 닫음
  - 출력 데이터는 버퍼에 모였다가 버퍼가 가득 차거나 `fflush`, `fclose`를 호출할 때 기록됨
- 동시에 열 수 있는 파일 수는 제한되어 있으므로 다 쓴 파일은 닫아야 함
- 프로그램이 정상 종료되면 열린 스트림은 모두 flush된 뒤 자동으로 닫힘
- `stdin`, `stdout`을 다른 파일에 연결하려면 `freopen`을 사용

---

## File Access (Cont'd - 6)

- 명령행 전달인자로 받은 파일들을 차례로 출력하는 `cat`(전달인자가 없으면 표준 입력을 출력)

[//]: # "INCLUDE: ./c/07/src/08_cat.c --to 10"

---

## File Access (Cont'd - 7)

[//]: # "INCLUDE: ./c/07/src/08_cat.c --from 12"

---

## Error Handling — Stderr and Exit

### `int ferror(FILE *fp)`

- 스트림 `fp`에 오류가 발생했으면 0이 아닌 값을 반환
- **출력 오류(e.g., 디스크 공간 부족)는 드물지만 확인해야 함**

### `int feof(FILE *fp)`

- 스트림 `fp`가 파일 끝에 도달했으면 0이 아닌 값을 반환

### `void exit(int status)`

- 선언은 `stdlib.h`에 있음
- 호출한 위치와 관계없이 프로그램 전체를 즉시 종료
  - 열린 스트림의 출력 버퍼를 flush하고 스트림을 닫음
- `status`는 프로그램을 실행한 쪽(셸)에 전달되는 종료 상태
  - 관례적으로 `0`은 정상 종료, `0`이 아닌 값은 비정상 종료
- `main`에서 `return status;`를 실행하면 `exit(status)`를 호출한 것과 같음

---

## Error Handling — Stderr and Exit (Cont'd - 1)

- 오류 처리를 개선한 `cat`(version 2)
  - 첫 버전은 **오류 메시지도 표준 출력으로 내보내므로** 출력을 파일로 재지정하면 오류 메시지가 파일에 섞임
  - 오류 메시지를 `stderr`로 내보내면 표준 출력을 재지정해도 **화면에 표시됨**
  - 비정상 종료 시 `exit`에 0이 아닌 값을 전달해 실패를 알림

[//]: # "INCLUDE: ./c/07/src/09_advanced_cat.c --to 11"

---

## Error Handling — Stderr and Exit (Cont'd - 2)

[//]: # "INCLUDE: ./c/07/src/09_advanced_cat.c --from 13 --to 33"

---

## Error Handling — Stderr and Exit (Cont'd - 3)

[//]: # "INCLUDE: ./c/07/src/09_advanced_cat.c --from 34"

---

## Line Input and Output

### `char *fgets(char *line, int maxline, FILE *fp)`

[//]: # "INCLUDE: ./c/07/src/10_line_io.c --from 4 --to 15 --no-comment"

- 스트림 `fp`에서 한 줄을 읽어 `line`에 저장하되, 최대 `maxline - 1`개 문자까지만 읽음
  - 줄 끝의 `'\n'`도 저장하며, 끝에 `'\0'`을 붙임
- 성공하면 `line`을, 한 글자도 읽기 전에 파일 끝이거나 오류가 나면 `NULL`을 반환

---

## Line Input and Output (Cont'd - 1)

### `int fputs(const char *line, FILE *fp)`

[//]: # "INCLUDE: ./c/07/src/10_line_io.c --from 19 --to 26 --no-comment"

- 문자열 `line`을 스트림 `fp`에 씀
  - `'\n'`을 자동으로 붙이지 않음
- 성공하면 음수가 아닌 값을, 오류가 나면 `EOF`를 반환

---

## Line Input and Output (Cont'd - 2)

### `char *gets(char *line)`

- 표준 입력에서 한 줄을 읽어 `line`에 저장하며, 끝의 `'\n'`은 `'\0'`으로 바꿈
- 배열 크기를 전달받지 않으므로 줄이 길면 **버퍼 오버플로우**가 발생함
  - C11에서 표준 라이브러리에서 제거됨, `fgets`를 사용할 것

### `int puts(const char *line)`

- 문자열을 표준 출력에 쓰고 끝에 `'\n'`을 추가

---

## Line Input and Output (Cont'd - 3)

- `fgets`로 다시 구현한 `getline` 함수

[//]: # "INCLUDE: ./c/07/src/11_getline.c"

- `fgets`로 표준 입력에서 한 줄을 읽고 `strlen`으로 길이를 반환
- 파일 끝이거나 오류가 나면 `0` 반환

---

## Miscellaneous Functions

- 자주 쓰는 표준 라이브러리 함수를 간단히 소개
  - 전체 목록은 교재(TCPL) Appendix B 참고

### 문자열 처리 함수 (`string.h`)

- 아래 함수들의 `s`, `t`는 `char *` 타입, `c`는 `int` 타입, `n`은 `size_t` 타입

```text
strcat(s,t)           concatenate t to end of s
strncat(s,t,n)        concatenate n characters of t to end of s
strcmp(s,t)           return negative, zero, or positive for
                        s < t, s == t, or s > t
strncmp(s,t,n)        same as strcmp but only in first n characters
strcpy(s,t)           copy t to s
strncpy(s,t,n)        copy at most n characters of t to s
strlen(s)             return length of s
strchr(s,c)           return pointer to first c in s, or NULL if not present
strrchr(s,c)          return pointer to last c in s, or NULL if not present
```

---

## Miscellaneous Functions (Cont'd - 1)

### 문자 분류 및 변환 함수 (`ctype.h`)

- 아래 함수들의 `c`는 `int` 타입이며 반환 타입도 `int`
  - `c`는 `unsigned char`로 표현 가능한 값 또는 `EOF`여야 함(그 외 값은 미정의 동작)
  - 문자 입력 함수의 반환값을 그대로 전달할 수 있도록 `int`를 사용

```text
isalpha(c)    non-zero if c is alphabetic, 0 if not
isupper(c)    non-zero if c is upper case, 0 if not
islower(c)    non-zero if c is lower case, 0 if not
isdigit(c)    non-zero if c is digit, 0 if not
isalnum(c)    non-zero if isalpha(c) or isdigit(c), 0 if not
isspace(c)    non-zero if c is blank, tab, newline, return, formfeed, vertical tab
toupper(c)    return c converted to upper case
tolower(c)    return c converted to lower case
```

---

## Miscellaneous Functions (Cont'd - 2)

### 문자 되돌리기: `int ungetc(int c, FILE *fp)`

- 문자 `c`를 입력 스트림 `fp`에 되돌려 놓으며, 성공하면 `c`, 실패하면 `EOF` 반환
  - 4장의 `ungetch`에 해당하는 표준 함수이며, 한 문자까지만 보장됨

### 시스템 명령 실행: `int system(const char *s)`

- 문자열 `s`의 명령(e.g., `mkdir`, `ls`)을 운영체제의 셸로 실행하고, 끝나면 프로그램 실행을 이어감
- 명령과 반환값의 의미는 운영체제에 따라 다름

[//]: # "INCLUDE: ./c/07/src/12_system.c"

---

## Miscellaneous Functions (Cont'd - 3)

### 메모리 관리 (`stdlib.h`)

```text
void *malloc(size_t size)
void *calloc(size_t nobj, size_t size)
void free(void *p)
```

- 6장(Self-referential Structures)에서 사용한 동적 메모리 함수
- `malloc(size)`: 초기화되지 않은 `size` 바이트를 할당, 실패 시 `NULL`
- `calloc(nobj, size)`: `size` 바이트 객체 `nobj`개를 할당하고 0으로 초기화, 실패 시 `NULL`
- 반환된 포인터는 모든 타입의 **정렬 요구사항(alignment)을 만족**
- `void *`는 어떤 객체 포인터 타입으로도 암묵적으로 변환되므로 C에서는 캐스트가 필요 없음
- `free(p)`: 할당받은 메모리를 해제
  - **해제한 메모리에 접근하면 미정의 동작**

---

## Miscellaneous Functions (Cont'd - 4)

### 수학 함수 (`math.h`)

- 아래 함수들의 전달인자와 반환 타입은 모두 `double`
- **Linux GCC에서는 링크 시 `-lm` 옵션으로 수학 라이브러리를 연결해야 함**(e.g., `gcc prog.c -lm`)

```text
sin(x)       sine of x, x in radians
cos(x)       cosine of x, x in radians
atan2(y,x)   arctangent of y/x, in radians
exp(x)       exponential function eˣ
log(x)       natural (base e) logarithm of x (x > 0)
log10(x)     common (base 10) logarithm of x (x > 0)
pow(x,y)     xʸ
sqrt(x)      square root of x (x ≥ 0)
fabs(x)      absolute value of x
```

---

## Miscellaneous Functions (Cont'd - 5)

### 난수 생성 (`stdlib.h`)

```text
int rand(void)
void srand(unsigned int seed)
```

- `rand()`: `0` ~ `RAND_MAX` 범위의 의사 난수(pseudo-random number) 정수 반환
  - `RAND_MAX`는 구현마다 다르며 최소 `32767`
- `srand(seed)`: 의사 난수 수열의 시작값(seed) 설정
  - `srand`를 호출하지 않으면 `srand(1)`을 호출한 것과 같음

---

## Miscellaneous Functions (Cont'd - 6)

- `time(NULL)`(현재 시각)을 seed로 사용해 실행할 때마다 다른 수열을 얻는 예
  - `frand()`: `[0, 1)` 범위의 실수 난수

[//]: # "INCLUDE: ./c/07/src/13_rand.c"

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §7 — "Input and Output"
- The C Programming Language, 2nd ed.(TCPL) §B — "Standard Library"
- ANSI C (C89) §4.9.6.2 — "The fscanf Function"
- ANSI C (C89) §4.8 — "Variable Arguments <stdarg.h>"
