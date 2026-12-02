<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Pointers and Arrays

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Pointers and Addresses

### ANSI C (C89) §1.6 — "Definitions of Terms"

> Object — a region of data storage in the execution environment, the contents of which can represent values.

- 객체(object): 값을 저장하는 메모리 영역(e.g., 변수, 배열 원소)

### 메모리의 구성

![w:550 center](img/00-memory.png)

- 메모리는 1 byte 크기 **cell**의 연속이며, 각 cell에는 고유한 **주소**(address)가 있음
- 여러 바이트를 차지하는 객체는 인접한 cell을 사용(LP64 기준: `short`은 2 cell, `int`는 4 cell)
- **포인터**(pointer): 객체나 함수를 가리키는 포인터 타입의 값, 또는 널 포인터 값
  - 가리키는 대상의 타입은 포인터 타입이 지정하며, 포인터 값의 표현은 구현에 따라 다름

---

## Pointers and Addresses (Cont'd - 1)

### 포인터 변수 선언

```text
type *identifier
```

- 포인터 변수: 포인터 값을 저장하는 변수
- 선언의 `*`는 연산자가 아니라 "`identifier`는 `type`을 가리키는 포인터"라는 선언 문법

![w:550 center](img/01-pointer.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 4 --to 6 --no-comment"

---

## Pointers and Addresses (Cont'd - 2)

### 객체의 포인터를 반환하는 단항 연산자 `&` (Address-of Operator)

- 피연산자 객체의 타입이 `T`이면 결과는 그 객체를 가리키는 `T *` 타입의 포인터
  - `T *`의 `T`는 가리키는 대상의 타입을 지정하며, 포인터 값이 숫자 주소라는 뜻은 아님
- `register` 변수와 비트 필드에는 사용할 수 없음

![w:550 center](img/02-address-of.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 10 --to 10 --no-comment"

- `&c`는 변수 `c`의 포인터 반환
- `p = &c`는 포인터 변수 `p`에 `c`의 포인터를 대입

---

## Pointers and Addresses (Cont'd - 3)

### 단항 연산자 `*` (Indirection Operator)

- 간접 참조(indirection): 포인터가 가리키는 대상에 접근
- 피연산자가 객체를 가리키는 포인터이면 결과는 그 객체를 나타내는 *lvalue*

| Category                                | `lvalue`                        | `rvalue`                                          |
| --------------------------------------- | ------------------------------- | ------------------------------------------------- |
| **Meaning**                             | Refers to a memory **location** | Represents a **value**, not necessarily in memory |
| **Can appear on left of `=`?**          | Yes                             | No                                                |
| **Has identifiable address?** (`&expr`) | Yes                             | No                                                |
| **Can be assigned to?**                 | Yes (e.g., `x = 5;`)            | No (e.g., `x + 1 = 5;` → error)                   |

- *lvalue*: 객체(메모리 위치)를 가리키는 표현식, *rvalue*: 표현식을 평가한 값
- *lvalue*는 값이 필요한 문맥에서 저장된 값(*rvalue*)으로 변환되나, *rvalue*는 *lvalue*가 될 수 없음
- `const` 객체나 배열 이름은 *lvalue*이지만 대입할 수 없음(수정 불가능한 *lvalue*)

---

## Pointers and Addresses (Cont'd - 4)

### 단항 연산자 `*`, `&`의 사용 예

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 19 --to 34 --no-comment"

- `&x`는 `x`를 가리키는 포인터 값(*rvalue*), `*ip`는 `ip`가 가리키는 객체 `x`(*lvalue*)
- 단항 연산자는 오른쪽에서 왼쪽으로 결합하므로 `++*ip`는 `++(*ip)`
  - `(*ip)++`의 괄호가 없으면 `*(ip++)`가 되어 포인터 `ip`가 증가함

---

## Pointers and Addresses (Cont'd - 5)

### 단항 연산자 `*`, `&`의 동작 분석

![center](img/03-mem-ptr.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 43 --to 44 --no-comment"

---

## Pointers and Addresses (Cont'd - 6)

![center](img/04-mem-ptr.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 48 --to 48 --no-comment"

![center](img/05-mem-ptr.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 52 --to 52 --no-comment"

---

## Pointers and Addresses (Cont'd - 7)

![center](img/06-mem-ptr.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 56 --to 56 --no-comment"

![center](img/07-mem-ptr.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 60 --to 60 --no-comment"

---

## Pointers and Function Arguments

### TCPL §1.8 — "Arguments — Call by Value"

> One aspect of C functions may be unfamiliar to programmers who are used to some other languages, particularly Fortran. In C, all function arguments are passed **"by value."** This means that the called function is given the values of its arguments in temporary variables rather than the originals. This leads to some different properties than are seen with **"call by reference"** languages like Fortran or with `var` parameters in Pascal, in which the called routine has access to the original argument, not a local copy.

- 1장에서 본 값에 의한 전달 때문에 아래 `swap`은 `main`의 `a`, `b`를 바꾸지 못함

[//]: # "INCLUDE: ./c/05/src/00_swap1.c --from 2 --to 8 --no-comment"
[//]: # "INCLUDE: ./c/05/src/00_swap1.c --from 16 --to 16 --no-comment"

---

## Pointers and Function Arguments (Cont'd - 1)

### 포인터 매개변수

- 매개변수는 전달인자 값(*rvalue*)의 복사본이므로 호출한 쪽의 변수를 바꿀 수 없음
- **변수를 가리키는 포인터를 전달하면, 함수가 간접 참조로 호출한 쪽의 변수에 접근할 수 있음**
  - 포인터 값 자체도 값으로 전달되지만, 복사된 포인터가 같은 객체를 가리킴

![center](img/08-swap.png)

---

## Pointers and Function Arguments (Cont'd - 2)

- 포인터 매개변수를 사용한 전달인자 교환

[//]: # "INCLUDE: ./c/05/src/01_swap2.c"

---

## Pointers and Function Arguments (Cont'd - 3)

- 포인터 매개변수를 사용한 정수 입력 함수 `getint`
  - 변환한 정수는 `*pn`에 저장하고, 반환값으로 상태(`EOF`, 숫자가 아니면 `0`, 정상이면 양수)를 돌려줌
  - 결과를 두 가지 돌려주기 위해 포인터 매개변수를 사용

[//]: # "INCLUDE: ./c/05/src/getint/getch.c --reference"
[//]: # "INCLUDE: ./c/05/src/getint/getint.c --to 6"

---

## Pointers and Function Arguments (Cont'd - 4)

[//]: # "INCLUDE: ./c/05/src/getint/getint.c --from 8"

---

## Pointers and Arrays

### 배열–포인터 대응 규칙

| Expression | Equivalent Pointer Expression |
| ---------- | ----------------------------- |
| `a[i]`     | `*(a + i)`                    |
| `&a[i]`    | `a + i`                       |

1. 배열 이름 `a`는 대부분의 문맥에서 **첫 번째 원소를 가리키는 포인터(`&a[0]`)로 변환**됨(decay, pointer to `T`)
2. **첨자 연산은 포인터 산술로 정의됨**

### ANSI C (C89) §3.2.2.1 — "Lvalues and Function Designators"

> Except when it is the operand of the sizeof operator or the unary & operator, or is a character string literal used to initialize an array of character type, an lvalue that has type "array of type" is converted to an expression that has type "pointer to type" that points to the initial element of the array object and is not an lvalue.

---

## Pointers and Arrays (Cont'd - 1)

### 배열 이름이 포인터로 변환되지 않는 경우

- 배열 이름이 `sizeof` 연산자의 피연산자인 경우

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 69 --to 71 --no-comment"

- 배열 이름이 주소 연산자(`&`)의 피연산자인 경우

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 75 --to 76 --no-comment"

- 문자열 리터럴로 `char` 배열을 초기화하는 경우

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 80 --to 81 --no-comment"

---

## Pointers and Arrays (Cont'd - 2)

### ANSI C (C89) §3.3.2.1 — "Array Subscripting"

> A postfix expression followed by an expression in square brackets [] is a subscripted designation of an element of an array object. The definition of the subscript operator [] is that E1[E2] is identical to (*(E1+(E2))).

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 90 --to 91 --no-comment"

- 첨자 연산은 **포인터 덧셈과 간접 참조**로 정의되며 덧셈은 교환법칙이 성립하므로 아래 항등 관계가 성립

```text
a[i] ≡ *(a + i) ≡ *(i + a) ≡ i[a]
```

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 100 --to 103 --no-comment"

---

## Pointers and Arrays (Cont'd - 3)

### 배열 선언

- 배열 선언의 `[]` 안은 배열의 크기이며, **양의 정수 상수 표현식**만 사용할 수 있음(C89에는 가변 길이 배열이 없음)
- 원소 타입이 `T`이면 `T` 타입 객체가 크기만큼 메모리에 **연속으로** 배치됨

![center](img/09-array.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 110 --to 111 --no-comment"

---

## Pointers and Arrays (Cont'd - 4)

### 배열 첨자 연산

![center](img/10-array.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 115 --to 116 --no-comment"

---

## Pointers and Arrays (Cont'd - 5)

### 음수 첨자 (Negative Subscript)

- 음수 첨자(인덱스)는 결과가 같은 배열 안을 가리키면 유효(e.g., `p = &a[2]`일 때 `p[-1]`은 `a[1]`)
- **`a[-1]`처럼 배열 범위를 벗어나면 미정의 동작**

[//]: # "INCLUDE: ./c/05/src/02_neg_index.c"

---

## Pointers and Arrays (Cont'd - 6)

### ANSI C (C89) §3.7.1 — "Function Definitions"

> A declaration of a parameter as "array of type" shall be adjusted to "pointer to type," and a declaration of a parameter as "function returning type" shall be adjusted to "pointer to function returning type".

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 124 --to 125 --no-comment"

- 함수 매개변수의 `char s[]`는 `char *s`로 조정됨(adjusted)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 133 --to 134 --no-comment"

- 전달인자 `arr`은 첫 원소를 가리키는 포인터로 변환되어 전달됨(decay, pointer to `T`)
- 배열을 전달할 때 **배열 전체가 아니라 첫 원소를 가리키는 포인터 값만 복사됨**(값에 의한 전달)

---

## Pointers and Arrays (Cont'd - 7)

- 포인터 매개변수로 문자열 길이를 계산하는 `strlen` 함수
  - `++s`는 함수의 지역 복사본만 증가시키므로 호출한 쪽의 포인터는 바뀌지 않음

[//]: # "INCLUDE: ./c/05/src/03_strlen.c"

---

## Address Arithmetic

- 포인터 덧셈·뺄셈은 같은 배열 객체의 범위 또는 마지막 원소의 다음 위치에서만 유효함
- 포인터와 정수 간 산술의 개념적 변위는 가리키는 타입(`T`)의 크기(`sizeof(T)`)를 기준으로 계산됨
- 포인터 뺄셈은 같은 배열 객체를 가리키는 포인터 사이에서만 유효하며, 결과가 `ptrdiff_t`로 표현 가능해야 함

### 포인터와 정수 간 덧셈/뺄셈

- 유효한 배열 범위 안에서 `p + n`과 `p - n`은 각각 *n*개 원소만큼 앞뒤로 이동하며, 바이트 변위는 개념적 설명임

| Expression | Description                                        | Address Computation (Conceptual)     |
| ---------- | -------------------------------------------------- | ------------------------------------ |
| `p + n`    | Returns the address `n` elements forward from `p`  | `p + (n × sizeof(T))`                |
| `p += n`   | Moves `p` forward by `n` elements                  | `p = p + (n × sizeof(T))`            |
| `p++`      | Moves `p` forward by 1 element                     | `p = p + sizeof(T)` (i.e., `p += 1`) |
| `p - n`    | Returns the address `n` elements backward from `p` | `p - (n × sizeof(T))`                |
| `p -= n`   | Moves `p` backward by `n` elements                 | `p = p - (n × sizeof(T))`            |
| `p--`      | Moves `p` backward by 1 element                    | `p = p - sizeof(T)` (i.e., `p -= 1`) |

---

## Address Arithmetic (Cont'd - 1)

### 포인터와 포인터 간 뺄셈/비교

- 같은 배열 객체의 원소 또는 마지막 다음 위치를 가리키는 포인터끼리 뺄셈 가능(결과가 `ptrdiff_t` 범위 안이어야 함)
- `==`, `!=`: 포인터 값의 동등성 비교, `<`, `>`, `<=`, `>=`: 같은 배열 원소 사이 등 C가 정한 경우에만 유효

![h:140 center](img/11-addr-arithmetic.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 141 --to 150 --no-comment"

---

## Address Arithmetic (Cont'd - 2)

- 주소 연산을 응용한 간결한 형태의 문자열 길이를 계산하는 `strlen` 함수

[//]: # "INCLUDE: ./c/05/src/04_adv_strlen.c"

- 문자열의 시작 주소(`s`)와 문자열의 마지막 주소(`p`)를 활용한 예
- `'\0'`을 가리키는 포인터에서 시작 포인터를 뺀 결과(원소 개수)가 **문자열의 길이**

---

## Address Arithmetic (Cont'd - 3)

### 기초적인 저장공간 할당기

![center](img/12-alloc.png)

- 스택 기반의 할당기이며, 런타임에 추가로 필요한 객체를 할당하거나 불필요한 객체를 반환할 수 있음
  - `allocbuf`는 `char` 타입 배열로, 고정된 크기의 메모리 버퍼 역할을 함
    - 추가적인 객체 사용 요청이 들어오면 해당 배열 공간을 제공
  - `allocp`는 `allocbuf` 내에서 현재 위치를 가리키는 포인터 변수
    - 스택 포인터 역할 수행

---

## Address Arithmetic (Cont'd - 4)

### 기초적인 저장공간 할당기 동작 예시 - `alloc`

![center](img/13-alloc-example.png)

[//]: # "INCLUDE: ./c/05/src/alloc/alloc.h --reference"

---

## Address Arithmetic (Cont'd - 5)

![center](img/14-alloc-example.png)

[//]: # "INCLUDE: ./c/05/src/alloc/main.c --from 6 --to 7 --no-comment"

---

## Address Arithmetic (Cont'd - 6)

[//]: # "INCLUDE: ./c/05/src/alloc/alloc.c --from 4 --to 22 --no-comment"

---

## Address Arithmetic (Cont'd - 7)

### 기초적인 저장공간 할당기 동작 예시 - `afree`

![center](img/15-alloc-example.png)

[//]: # "INCLUDE: ./c/05/src/alloc/main.c --from 11 --to 12 --no-comment"

---

## Address Arithmetic (Cont'd - 8)

[//]: # "INCLUDE: ./c/05/src/alloc/alloc.c --from 26 --to 31 --no-comment"

---

## Character Pointers and Functions

### 문자열과 포인터

![center](img/16-strings.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 160 --to 160 --no-comment"

- 문자열 리터럴은 이름 없는 정적 `char` 배열이며, 수정하면 미정의 동작
- `pmessage`는 문자열 리터럴의 첫 문자를 가리키는 포인터 변수이며 **문자열을 담고 있지 않음**
- `*pmessage`로 읽을 수는 있으나 수정하면 미정의 동작
- `pmessage`가 다른 곳을 가리키도록 바꾸는 것은 가능

---

## Character Pointers and Functions (Cont'd - 1)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 164 --to 164 --no-comment"

- 문자 배열을 만들고 초기화자 `"now is the time"`의 문자를 **복사**하여 초기화
- **마지막 원소에는 널 문자(`'\0'`)가 자동으로 저장됨**
- **배열이 문자열을 직접 담고 있으므로** 원소를 읽고 수정할 수 있음
- `amessage`는 항상 같은 배열을 나타내며 다른 곳을 가리키게 할 수 없음

---

## Character Pointers and Functions (Cont'd - 2)

### 배열 크기에 따른 배열 초기화 규칙

> An array may be initialized by following its declaration with a list of initializers enclosed in braces and separated by commas.

| Size Specified | Initializer Count Relation | Result                              | Valid? |
| -------------- | -------------------------- | ----------------------------------- | ------ |
| n              | < n                        | Remaining elements set to 0         | Yes    |
| n              | == n                       | Fully initialized                   | Yes    |
| n              | > n                        | Error: too many initializers        | No     |
| unspecified    | N/A                        | Size inferred from number of values | Yes    |

---

## Character Pointers and Functions (Cont'd - 3)

- 유효한 배열 초기화

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 174 --to 181 --no-comment"

- 유효하지 않은 배열 초기화

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 188 --to 189 --no-comment"

---

## Character Pointers and Functions (Cont'd - 4)

### 문자열 함수

- C에는 문자열 전체를 다루는 연산자가 없으므로 표준 함수를 쓰거나 직접 구현함
- 문자열 표준 함수의 선언은 `<string.h>` 헤더 파일에 있음
- 문자열 `t`를 `s`로 복사하는 `strcpy` 함수(배열 첨자 버전)

[//]: # "INCLUDE: ./c/05/src/05_strcpy1.c"

---

## Character Pointers and Functions (Cont'd - 5)

- 포인터 버전 `strcpy` 함수
  - `*s++ = *t++`: 현재 문자를 복사한 뒤 두 포인터를 다음 문자로 이동

[//]: # "INCLUDE: ./c/05/src/06_strcpy2.c"

- `'\0'`과의 비교를 생략한 버전

[//]: # "INCLUDE: ./c/05/src/07_strcpy3_ignore.c"

- 대입 표현식의 값은 대입된 값이므로 `'\0'`을 복사한 순간 조건이 거짓이 되어 종료
  - **`'\0'`의 값은 `0`**
- GCC `-Wall`은 조건 위치의 대입에 경고를 냄
  - 의도를 밝히려면 `while ((*s++ = *t++))`처럼 괄호를 한 번 더 씀

---

## Character Pointers and Functions (Cont'd - 6)

- 두 문자열을 사전 순으로 비교하는 `strcmp` 함수
  - `s`가 앞서면 음수, 같으면 `0`, 뒤서면 양수 반환

[//]: # "INCLUDE: ./c/05/src/08_strcmp1.c"

---

## Character Pointers and Functions (Cont'd - 7)

- 포인터 버전 `strcmp` 함수

[//]: # "INCLUDE: ./c/05/src/09_strcmp2.c"

---

## Character Pointers and Functions (Cont'd - 8)

### 포인터를 활용한 스택 연산

- `*`, `++`, `--`는 우선순위가 같고 오른쪽에서 왼쪽으로 결합(TCPL 표 기준)
  - `*p++ = val`: `val`을 `*p`에 저장한 뒤 `p`를 증가(push)
  - `val = *--p`: `p`를 먼저 감소시킨 뒤 `*p`를 읽음(pop)

![center](img/17-stack.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 196 --to 198 --no-comment"

---

## Character Pointers and Functions (Cont'd - 9)

![center](img/18-stack.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 202 --to 202 --no-comment"

---

## Character Pointers and Functions (Cont'd - 10)

![center](img/19-stack.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 206 --to 206 --no-comment"

![center](img/20-stack.png)

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 210 --to 210 --no-comment"

---

## Pointer Arrays; Pointers to Pointers

- 입력된 줄들을 사전 순으로 정렬하는 프로그램

```text
read all the lines of input
sort them
print them in order
```

```text
.
├── alloc.c
├── getline.c
├── line.c
├── main.c
└── qsort.c
```

[//]: # "INCLUDE: ./c/05/src/sort1/Makefile --reference"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 1)

![center](img/21-sort-strings.png)

- 줄 자체를 2차원 배열에 담아 직접 정렬하면 비효율적
  1. 가장 긴 줄을 기준으로 모든 행의 크기를 잡아야 함
  2. 교환할 때마다 줄 길이만큼 문자를 복사해야 함
- 각 줄을 가리키는 포인터의 배열(`lineptr`)을 정렬하면 효율적
  - **줄 내용은 그대로 두고 포인터만 교환**

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 2)

- `alloc.c`

[//]: # "INCLUDE: ./c/05/src/sort1/alloc.c --to 19"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 3)

[//]: # "INCLUDE: ./c/05/src/sort1/alloc.c --from 21"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 4)

- `getline.c`

[//]: # "INCLUDE: ./c/05/src/sort1/getline.c"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 5)

- `line.c`

[//]: # "INCLUDE: ./c/05/src/sort1/line.c --to 11"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 6)

[//]: # "INCLUDE: ./c/05/src/sort1/line.c --from 13"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 7)

- `main.c`

[//]: # "INCLUDE: ./c/05/src/sort1/main.c --to 9"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 8)

[//]: # "INCLUDE: ./c/05/src/sort1/main.c --from 11"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 9)

- `qsort.c`

[//]: # "INCLUDE: ./c/05/src/sort1/qsort.c --to 20"

---

## Pointer Arrays; Pointers to Pointers (Cont'd - 10)

[//]: # "INCLUDE: ./c/05/src/sort1/qsort.c --from 22"

---

## Multi-dimensional Arrays

![center](img/22-multi-dim-arr.png)

---

## Multi-dimensional Arrays (Cont'd - 1)

### 2차원 배열

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 217 --to 222 --no-comment"

- 2차원 배열은 원소가 1차원 배열인 배열이며, 행 단위로 연속 배치됨(row-major)
- 표현식 `matrix[i][j]`는 `*(*(matrix + i) + j)`로 계산
- 첫 원소부터의 원소 오프셋은 `(i * <COLUMNS>) + j`

---

## Multi-dimensional Arrays (Cont'd - 2)

### 3차원 배열

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 240 --to 249 --no-comment"

- 표현식 `cube[i][j][k]`는 `*(*(*(cube + i) + j) + k)`로 계산
- 첫 원소부터의 원소 오프셋은 `(i * <ROWS> * <COLUMNS>) + (j * <COLUMNS>) + k`

---

## Multi-dimensional Arrays (Cont'd - 3)

### *n*차원 배열의 생략 가능한 차원과 불가능한 차원

- 첫 번째 차원은 초기화자가 있는 배열 선언과 함수 매개변수 선언에서 생략 가능
- **나머지 차원은 반드시 명시해야 함**

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 231 --to 231 --no-comment"

#### *n*차원 배열의 첫 번째 차원 생략 가능 이유

1. 초기화자가 있으면 **초기화자 개수를 나머지 차원의 크기로 나눠 첫 번째 차원을 계산**할 수 있음
2. 배열 매개변수는 첫 원소를 가리키는 포인터(e.g., `int (*)[2]`)로 조정되므로 첫 번째 차원이 필요 없음
3. 나머지 차원은 원소의 크기를 정해 오프셋 계산에 쓰이므로 생략할 수 없음

---

## Multi-dimensional Arrays (Cont'd - 4)

### 날짜 변환 프로그램

```text
.
├── day.c
├── main.c
└── month_name.c
```

[//]: # "INCLUDE: ./c/05/src/day/Makefile --reference"

---

## Multi-dimensional Arrays (Cont'd - 5)

- `day.c`

[//]: # "INCLUDE: ./c/05/src/day/day.c --to 16"

---

## Multi-dimensional Arrays (Cont'd - 6)

[//]: # "INCLUDE: ./c/05/src/day/day.c --from 18"

---

## Multi-dimensional Arrays (Cont'd - 7)

- `main.c`

[//]: # "INCLUDE: ./c/05/src/day/main.c"

---

## Multi-dimensional Arrays (Cont'd - 8)

- `month_name.c`

[//]: # "INCLUDE: ./c/05/src/day/month_name.c"

### 포인터 배열 초기화

- 포인터 배열: 원소가 포인터인 배열
- `name`의 각 원소는 문자열 리터럴(이름 없는 정적 배열, 보통 .rodata 영역)의 첫 문자를 가리킴
- `name`을 `static`으로 선언해 프로그램 시작 시 한 번만 초기화되게 함

---

## Pointers vs Multi-dimensional Arrays

### 2차원 배열과 포인터 배열 간 차이

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 258 --to 259 --no-comment"

![center](img/23-name.png)

- 포인터 배열의 각 행 길이는 **가변**(총 4개의 포인터 변수를 연속적으로 메모리에 할당)
  - 문자열 26(14 + 4 + 4 + 4) bytes + 포인터 32(8 × 4, LP64 기준) bytes 사용

![center](img/24-aname.png)

- 2차원 배열의 각 행 길이는 **고정**(15 × 4 = 60 bytes를 연속으로 할당)

---

## Command-line Arguments

### `main` 함수의 다른 형태

[//]: # "INCLUDE: ./c/05/src/10_command_line_args.c --from 5 --to 5 --no-comment"

- 프로그램 실행 시 명령행에 적은 문자열들을 `main` 함수가 전달받는 형태

### `argc` (Argument Count)

- 명령행 전달인자의 개수(프로그램 이름 포함)
  - 보통 1 이상(e.g., `./prog`만 실행하면 `1`), 표준은 0 이상만 보장

### `argv` (Argument Vector)

- 각 명령행 전달인자 문자열을 가리키는 포인터의 배열
- `argv[0]`: 프로그램 이름(e.g., `"./prog"`)
- `argv[1]` ~ `argv[argc - 1]`: 사용자가 전달한 전달인자
- `argv[argc]`: 널 포인터(전달인자 목록의 끝)

---

## Command-line Arguments (Cont'd - 1)

- 프로그램으로 전달한 인자를 출력하는 프로그램

![center](img/25-command-line-args.png)

[//]: # "INCLUDE: ./c/05/src/10_command_line_args.c"

---

## Command-line Arguments (Cont'd - 2)

- 프로그램으로 전달한 인자를 출력하는 프로그램(두 번째 버전)

[//]: # "INCLUDE: ./c/05/src/11_command_line_args_2nd.c"

---

## Command-line Arguments (Cont'd - 3)

- 프로그램으로 전달한 인자를 출력하는 프로그램(세 번째 버전)

[//]: # "INCLUDE: ./c/05/src/12_command_line_args_3rd.c"

---

## Command-line Arguments (Cont'd - 4)

- 4장의 패턴 검색 프로그램 개선
  - 4장의 프로그램은 패턴이 코드에 고정되어 있어 패턴을 바꿀 때마다 다시 빌드해야 함
  - 명령행 전달인자로 패턴을 받으면 코드 수정 없이 패턴을 바꿀 수 있음

```text
./find -x -n <PATTERN>
```

- `-x` (for except)
  - 패턴이 포함된 문자열을 제외한 모든 문자열 출력
- `-n` (for number)
  - 문자열 출력 시 행 번호를 같이 출력
- `<PATTERN>`
  - 찾고자 하는 패턴 입력
- 옵션(`-`로 시작하는 전달인자)은 순서와 관계없이 사용 가능
  - 묶어서 사용 가능(e.g., `./find -nx <PATTERN>`)

---

## Command-line Arguments (Cont'd - 5)

[//]: # "INCLUDE: ./c/05/src/grep/Makefile --reference"
[//]: # "INCLUDE: ./c/05/src/grep/main.c --to 13"

---

## Command-line Arguments (Cont'd - 6)

[//]: # "INCLUDE: ./c/05/src/grep/main.c --from 15 --to 31"

---

## Command-line Arguments (Cont'd - 7)

[//]: # "INCLUDE: ./c/05/src/grep/main.c --from 33"

- `strstr(line, *argv)`(`string.h`): `line`에서 패턴 `*argv`가 처음 나타나는 위치를 찾음
  - 찾으면 그 위치를 가리키는 포인터를, 없으면 `NULL`을 반환
- `(*++argv)[0]`: 다음 전달인자의 첫 문자, `*++argv[0]`: 현재 전달인자의 다음 문자

---

## Pointers to Functions

- 함수 포인터: 함수를 가리키는 포인터
  - `void (*fp)(void)`: 전달인자가 없고 `void`를 반환하는 함수를 가리키는 포인터
- 함수 이름은 대부분의 문맥에서 그 함수를 가리키는 포인터로 변환됨(`msg`와 `&msg`는 같은 값)

---

## Pointers to Functions (Cont'd - 1)

- 함수 포인터로 `msg` 함수를 호출하는 예

[//]: # "INCLUDE: ./c/05/src/13_function_ptr.c"

---

## Pointers to Functions (Cont'd - 2)

- 함수 포인터 선언에서 **`(*name)`의 괄호는 생략할 수 없음**
  - 괄호가 없으면 `void *`를 반환하는 함수의 선언이 됨

[//]: # "INCLUDE: ./c/05/src/_snippet.c --from 267 --to 270 --no-comment"

### `void *` 타입

- 객체 포인터 타입을 오갈 수 있는 범용 포인터(generic pointer); 함수 포인터와의 변환은 보장되지 않음
- 타입 정보가 없으므로 간접 참조는 사용할 수 없음
  - `void *` 포인터 변수는 객체 타입을 특정하지 않은 포인터 값을 저장
- 간접 참조는 다른 타입으로의 변환이 선행되어야 가능

---

## Pointers to Functions (Cont'd - 3)

- 명령행 전달인자로 비교 방법을 결정하는 정렬 프로그램
  - `-n` 옵션이 전달되면 각 줄을 숫자로 해석하여 정렬
  - `-n` 옵션이 없다면 각 줄을 문자열로 해석하여 정렬
- `qsort`는 비교 함수를 함수 포인터 `comp`로 전달받아 비교 방법과 무관하게 동작

```text
.
├── alloc.c
├── getline.c
├── line.c
├── main.c
├── numcmp.c
└── qsort.c
```

[//]: # "INCLUDE: ./c/05/src/sort2/Makefile --reference"

---

## Pointers to Functions (Cont'd - 4)

- `main.c`

[//]: # "INCLUDE: ./c/05/src/sort2/main.c --to 12"

---

## Pointers to Functions (Cont'd - 5)

[//]: # "INCLUDE: ./c/05/src/sort2/main.c --from 14"

- `strcmp`, `numcmp`를 `int (*)(void *, void *)`로 캐스트해 전달(TCPL 방식)
  - 엄밀히는 호환되지 않는 함수 타입으로 호출하므로 미정의 동작
    - 표준 `qsort`는 `const void *`를 받는 비교 함수를 사용

---

## Pointers to Functions (Cont'd - 6)

- `qsort.c`

[//]: # "INCLUDE: ./c/05/src/sort2/qsort.c --to 19"

---

## Pointers to Functions (Cont'd - 7)

[//]: # "INCLUDE: ./c/05/src/sort2/qsort.c --from 21"

---

## Pointers to Functions (Cont'd - 8)

- `numcmp.c`

[//]: # "INCLUDE: ./c/05/src/sort2/numcmp.c"

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §5 — "Pointers and Arrays"
- The C Programming Language, 2nd ed.(TCPL) §1.8 — "Arguments — Call by Value"
- ANSI C (C89) §1.6 — "Definitions of Terms"
- ANSI C (C89) §3.2.2.1 — "Lvalues and Function Designators"
- ANSI C (C89) §3.3.2.1 — "Array Subscripting"
- ANSI C (C89) §3.7.1 — "Function Definitions"
