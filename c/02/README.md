<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Types, Operators and Expressions

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Variable Names

- 영문자, 숫자, 밑줄(`_`)로 구성
- **첫 글자로 숫자를 사용할 수 없음**

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 4 --to 6 --no-comment"

- ANSI C는 `_`로 시작하는 식별자 일부를 표준 라이브러리와 구현(컴파일러) 내부용으로 예약함
  - 밑줄로 시작하는 변수명은 문법상 허용되나 **표준 헤더의 식별자와 충돌할 수 있으므로 사용하지 않음**

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 10 --to 10 --no-comment"

- 대문자와 소문자는 서로 다른 문자로 구분됨

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 14 --to 14 --no-comment"

---

## Variable Names (Cont'd)

- 예약어(keywords)는 변수명으로 사용할 수 없음
  - e.g., `while`, `for`, `int`, `float`
- 변수명은 용도를 나타내는 이름을 사용
- 지역 변수는 함수 안에서만 쓰이므로 **짧은 이름**(e.g., `i`, `n`)을 권장
- 외부 변수는 여러 함수에서 쓰이므로 이름만으로 용도를 알 수 있는 **긴 이름**을 권장

[//]: # "INCLUDE: ./c/02/src/00_variable_name.c"

---

## Data Types and Sizes

### 기본 타입

- `char`, `int`, `float`, `double` 네 종류의 타입이 있음
- `int`에 한정사(qualifier) `short`, `long`을 붙여 표현 범위를 조절할 수 있음
  - `short` (`short int`), `long` (`long int`)
  - 한정사는 TCPL의 용어이며 C 표준의 용어는 타입 지정자(type specifier)

| Type     | Description                                                                         |
| -------- | ----------------------------------------------------------------------------------- |
| `char`   | Represents a single character, typically 1 byte in size                             |
| `int`    | Represents an integer value, **usually 4 bytes** in size                            |
| `float`  | Represents a floating-point number with single precision, typically 4 bytes in size |
| `double` | Represents a floating-point number with double precision, typically 8 bytes in size |
| `short`  | Represents a short integer, typically 2 bytes in size                               |
| `long`   | Represents a long integer, typically 4 or 8 bytes in size depending on the system   |

---

## Data Types and Sizes (Cont'd - 1)

- 정수 타입 크기는 데이터 모델(CPU 구조와 운영체제 조합으로 결정되는 기본 타입 크기)에 의존
  - e.g., x86-64 CPU에 64비트 Windows 운영체제 설치 시 데이터 모델은 **LLP64**
  - e.g., x86-64 CPU에 32비트 Windows 운영체제 설치 시 데이터 모델은 **ILP32**

![center](img/00-data-model.png)

- 모든 데이터 모델이 지키는 C 표준의 규칙(8비트 바이트 기준)
  1. `short`, `int` 타입은 2바이트 이상
  2. `long` 타입은 4바이트 이상
  3. `short` 타입의 크기는 `int` 타입보다 클 수 없음
  4. `int` 타입의 크기는 `long` 타입보다 클 수 없음

---

## Data Types and Sizes (Cont'd - 2)

### 부호 타입(`signed`)과 무부호 타입(`unsigned`)

- `char`와 정수 타입(`short`, `int`, `long`)에 **한정사 `signed` 또는 `unsigned`를 붙여 부호 유무를 지정**할 수 있음
  - 생략하면 `short`, `int`, `long`은 부호 타입(e.g., `int`는 `signed int`)
- 무부호 타입은 0과 양수만 표현(**음수 표현 불가**)
  - e.g., 8비트 `unsigned char`의 표현 범위는 `0` ~ `255`
- 부호 타입은 양수와 음수를 모두 표현
  - 음수 표현 방식은 구현 정의(implementation-defined, 구현이 정하고 문서화하는 동작)
  - e.g., 8비트 2의 보수 구현에서 `signed char`의 표현 범위는 `-128` ~ `127`
- 한정사 없는 `char`의 부호 유무도 구현 정의(e.g., x86-64 GCC는 부호, AArch64 Linux GCC는 무부호)
  - 출력 가능한 ASCII 문자(`0` ~ `127`)는 두 경우 모두 올바르게 표현됨

---

## Data Types and Sizes (Cont'd - 3)

### LP64 데이터 모델의 타입 크기 - `char`

[//]: # "INCLUDE: ./c/02/src/01_char.c"

```text
char size               :                    1
Minimum signed char     :                 -128
Maximum signed char     :                  127
Maximum unsigned char   :                  255
```

---

## Data Types and Sizes (Cont'd - 4)

### LP64 데이터 모델의 타입 크기 - `short`

[//]: # "INCLUDE: ./c/02/src/02_short.c"

```text
short size              :                    2
Minimum signed short    :               -32768
Maximum signed short    :                32767
Maximum unsigned short  :                65535
```

---

## Data Types and Sizes (Cont'd - 5)

### LP64 데이터 모델의 타입 크기 - `int`

[//]: # "INCLUDE: ./c/02/src/03_int.c"

```text
int size                :                    4
Minimum signed int      :          -2147483648
Maximum signed int      :           2147483647
Maximum unsigned int    :           4294967295
```

---

## Data Types and Sizes (Cont'd - 6)

### LP64 데이터 모델의 타입 크기 - `long`

[//]: # "INCLUDE: ./c/02/src/04_long.c"

```text
long size               :                    8
Minimum signed long     : -9223372036854775808
Maximum signed long     :  9223372036854775807
Maximum unsigned long   : 18446744073709551615
```

---

## Data Types and Sizes (Cont'd - 7)

### 정수 타입 변환 지정자 - `char`, `short`, `int`

[//]: # "INCLUDE: ./c/02/src/03_int.c --from 8 --to 10 --no-comment"

- 부호 타입 정수 값 출력 시 `%d` 사용
- 무부호 타입 정수 값 출력 시 `%u` 사용

### 확장 정수 타입 변환 지정자 - `long`

[//]: # "INCLUDE: ./c/02/src/04_long.c --from 8 --to 10 --no-comment"

- 부호 타입 확장 정수 값 출력 시 `%ld` 사용
- 무부호 타입 확장 정수 값 출력 시 `%lu` 사용

---

## Data Types and Sizes (Cont'd - 8)

> 다음 코드의 실행 결과는?

[//]: # "INCLUDE: ./c/02/src/05_overflow.c"

![center h:200](img/01-overflow.png)

---

## Data Types and Sizes (Cont'd - 9)

### MSB (Most Significant Bit)

- 최상위 비트: 정수를 표현하는 비트 중 **가중치가 가장 큰** 비트
- 2의 보수를 사용하는 부호 타입 정수에서는 MSB가 **부호**를 결정
  - `1` in MSB → Negative number (**using two's complement**, `1000 0000` is `-128` )

| 7 (MSB) | 6   | 5   | 4   | 3   | 2   | 1   | 0   | Value (`signed char`) |
| ------- | --- | --- | --- | --- | --- | --- | --- | --------------------- |
| 0       | 0   | 0   | 0   | 0   | 0   | 0   | 0   | `0`                   |
| 0       | 0   | 0   | 0   | 0   | 0   | 0   | 1   | `1`                   |
| 0       | 0   | 0   | 0   | 0   | 0   | 1   | 0   | `2`                   |
| ...     | ... | ... | ... | ... | ... | ... | ... | ...                   |
| 0       | 1   | 1   | 1   | 1   | 1   | 1   | 1   | `127`                 |
| 1       | 0   | 0   | 0   | 0   | 0   | 0   | 0   | `-128`                |
| 1       | 0   | 0   | 0   | 0   | 0   | 0   | 1   | `-127`                |
| ...     | ... | ... | ... | ... | ... | ... | ... | ...                   |
| 1       | 1   | 1   | 1   | 1   | 1   | 1   | 1   | `-1`                  |

---

## Data Types and Sizes (Cont'd - 10)

- 무부호 타입 정수에서는 MSB가 **부호가 아닌 가장 큰 가중치**를 표현하는 데 사용됨
  - No negative numbers → `1000 0000` is `128`, `1111 1111` is `255`

| 7 (MSB) | 6   | 5   | 4   | 3   | 2   | 1   | 0   | Value (`unsigned char`) |
| ------- | --- | --- | --- | --- | --- | --- | --- | ----------------------- |
| 0       | 0   | 0   | 0   | 0   | 0   | 0   | 0   | `0`                     |
| 0       | 0   | 0   | 0   | 0   | 0   | 0   | 1   | `1`                     |
| 0       | 0   | 0   | 0   | 0   | 0   | 1   | 0   | `2`                     |
| ...     | ... | ... | ... | ... | ... | ... | ... | ...                     |
| 0       | 1   | 1   | 1   | 1   | 1   | 1   | 1   | `127`                   |
| 1       | 0   | 0   | 0   | 0   | 0   | 0   | 0   | `128`                   |
| 1       | 0   | 0   | 0   | 0   | 0   | 0   | 1   | `129`                   |
| 1       | 0   | 0   | 0   | 0   | 0   | 1   | 0   | `130`                   |
| ...     | ... | ... | ... | ... | ... | ... | ... | ...                     |
| 1       | 1   | 1   | 1   | 1   | 1   | 1   | 1   | `255`                   |

---

## Data Types and Sizes (Cont'd - 11)

### 음의 정수 표현 방법 1 - 부호화 절대치 (Sign-Magnitude)

![center h:240](img/02-sign-magnitude.png)

- MSB는 부호를, 나머지 비트는 절댓값을 저장
- **0을 표현하는 방법이 두 가지**(`0000`, `1000`)
- 일반 이진 덧셈으로는 음수가 포함된 덧셈 결과가 맞지 않아 **별도의 연산 회로가 필요**

```text
-5:   1101
+3:   0011
--------
    1 0000 ≠ -2 (1010)
```

---

## Data Types and Sizes (Cont'd - 12)

### 음의 정수 표현 방법 2 - 보수 (Complement)

- 보수를 사용하면 뺄셈을 덧셈으로 바꿔 계산할 수 있음
- *n*진수는 ***n*의 보수**와 ***n - 1*의 보수**를 사용할 수 있음
  - 10진수는 10의 보수와 9의 보수를, 2진수는 2의 보수와 1의 보수 사용 가능

#### 임의의 *n*진수 *X*에 대한 *n - 1*의 보수

- $(n^k - 1) - X\text{, where } n \text{ is the base and } k \text{ is the number of digits}$

#### 임의의 *n*진수 *X*에 대한 *n*의 보수

- $n^k - X\text{, where } n \text{ is the base and } k \text{ is the number of digits}$

---

## Data Types and Sizes (Cont'd - 13)

### 1의 보수(1's Complement)

![center](img/03-complement1.png)

- 2진수 *X*의 모든 비트를 반전하면 1의 보수
- **0을 표현하는 방법이 두 가지**(`0000`, `1111`)

---

## Data Types and Sizes (Cont'd - 14)

- e.g., 1의 보수를 사용한 2진수 $1101 - 0111$ 계산

1. $0111$의 1의 보수 계산: $1111 - 0111 = 1000$ (모든 비트 반전, $k = 4$)
2. $1101 + 1000 = 10101$
3. 가장 왼쪽 자리(올림수, carry) 제거: $10101 → 0101$
4. 제거한 올림수를 가장 오른쪽 자리에 더하여 보정(end-around carry): $0101 + 1 = 0110$ ($6_{10}$)

---

## Data Types and Sizes (Cont'd - 15)

### 2의 보수(2's Complement)

![center](img/04-complement2.png)

- 2진수 *X*의 모든 비트를 반전한 뒤 1을 더하면 2의 보수(1의 보수 + 1)
- **0의 표현이 하나뿐임**(`0000`)
- 덧셈 회로 하나로 덧셈과 뺄셈을 모두 처리할 수 있어 대부분의 CPU가 채택

---

## Data Types and Sizes (Cont'd - 16)

- e.g., 2의 보수를 사용한 2진수 $1101 - 0111$ 계산

1. $0111$의 2의 보수 계산: $(1111 - 0111) + 1 = 1001$ (1의 보수 + 1, $k = 4$)
2. $1101 + 1001 = 10110$
3. 가장 왼쪽 자리(올림수, carry) 제거 및 종료: $10110 → 0110$ ($6_{10}$)

---

## Data Types and Sizes (Cont'd - 17)

### Integer Overflow

![center](img/05-integer-overflow.png)

> The condition that occurs when a calculation produces a result that is greater in magnitude than that which a given register or storage location can store or represent.

---

## Data Types and Sizes (Cont'd - 18)

- 연산 결과의 크기(magnitude)가 **타입의 표현 범위를 벗어나면** 오버플로우 발생
  - e.g., 4비트 2의 보수(*k* = 4)의 표현 범위
    - 양수: `0000` ~ `0111`(`0` ~ `7`), 음수: `1000` ~ `1111`(`-8` ~ `-1`)
  1. `+7`(`0111`)에 1을 더하면 오버플로우(`+8`을 표현하려면 비트가 하나 더 필요)
  2. `-8`(`1000`)에서 1을 빼면 오버플로우(`-9`를 표현하려면 비트가 하나 더 필요)
- C에서 **부호 타입 정수의 오버플로우는 미정의 동작**(undefined behavior, 표준이 결과를 정하지 않은 동작)
  - 무부호 타입 정수는 오버플로우가 없으며, 결과를 2ⁿ으로 나눈 나머지로 계산(wrap-around)

> NB: The term **underflow** normally refers to floating point numbers only!

---

## Data Types and Sizes (Cont'd - 19)

> Counting just 50,000 sheep should do the trick... What?

![center](img/06-meme-sheep.png)

---

## Data Types and Sizes (Cont'd - 20)

> 다음 코드의 실행 결과는?

[//]: # "INCLUDE: ./c/02/src/06_precision.c"

![center h:200](img/07-precision.png)

---

## Data Types and Sizes (Cont'd - 21)

### 고정소수점 (Fixed-Point)

- 소수점 위치를 고정해 정수부와 소수부에 비트를 나눠 주는 방식
  - C 표준 타입이 아니며 필요하면 정수 타입으로 직접 구현
- 표현 단위(e.g., 소수부 6비트면 2⁻⁶)의 정수배인 값은 오차 없이 표현하나, **표현 범위가 좁음**
- 1 byte, 2 bytes, 4 bytes 고정소수점 타입 정의 예

![center](img/08-fixed-point.png)

| Size    | Sign  | Integer Part | Fractional Part |
| ------- | ----- | ------------ | --------------- |
| 1 byte  | 1 bit | 4 bits       | 3 bits          |
| 2 bytes | 1 bit | 9 bits       | 6 bits          |
| 4 bytes | 1 bit | 15 bits      | 16 bits         |

---

## Data Types and Sizes (Cont'd - 22)

- e.g., 고정소수점을 사용해 `36.25`, `-36.25`를 2 bytes로 표현한 예

```text
        S.(1) |   Int.(9)   | Frac.(6)    Fixed-Point Representation
+36.25:   0   | 0 0010 0100 | 01 0000   →      0000 1001 0001 0000
-36.25:   1   | 0 0010 0100 | 01 0000   →      1000 1001 0001 0000
```

---

## Data Types and Sizes (Cont'd - 23)

### 부동소수점 (Floating-Point)

- 수를 부호·지수·가수로 나눠 $(-1)^S \times 1.M \times 2^{E - bias}$ 형태로 표현하는 방식
  - IEEE 754(IEEE Standard for Floating-Point Arithmetic)가 표준 형식을 정의
- C의 부동소수점 타입
  - `float` (single precision)
  - `double` (double precision)
  - `long double` (extended precision): 크기와 정밀도는 구현 정의(e.g., x86-64 Linux GCC는 80비트 확장 정밀도)
- 고정소수점보다 연산이 복잡함
- **오차가 발생할 수 있지만 표현 범위가 매우 넓음**

---

## Data Types and Sizes (Cont'd - 24)

### 단정도 부동소수점 (Single-Precision Floating-Point)

![center](img/09-single-precision.png)

$$(-1)^S \times 1.M \times 2^{E - 127}$$

- **4 bytes**로 실수를 표현하는 방식
- 부호부(*S*, sign) **1 bit**, 지수부(*E*, exponent) **8 bits**, 가수부(*M*, mantissa) **23 bits**
- 실수를 2진수로 바꾼 뒤 `1.xxx × 2ⁿ` 형태로 **정규화**하여 각 부분에 저장
- 가수부는 23 bits이지만 **24 bits의 정밀도**를 가짐
  - 정규화된 수의 맨 앞 `1`은 저장하지 않고 암묵적으로 포함(implicit bit, hidden bit)

---

## Data Types and Sizes (Cont'd - 25)

- e.g., 단정도 부동소수점을 사용해 `37.25`를 표현한 예

```text
- Integer Part                             : 10 0101
- Fractional Part                          :      01
- Fixed-Point Representation               : 10 0101.01
- Normalized Floating-Point Representation :       1.0010 101 × 2⁵
- IEEE 754 Floating-Point Representation   : (1). S:         0 (positive: 0, negative: 1)
                                             (2). E: 1000 0100 (E - 127 = 5, E = 132)
                                             (3). M:  001 0101 (fill the rest bits with 0)
                                           : 0100 0010 0001 0101 0000 0000 0000 0000
```

---

## Data Types and Sizes (Cont'd - 26)

### 단정도 부동소수점의 미리 정의된 형태

- *E* = `0`, *M* = `0`
  - 부동소수점에서 0(`±0`)을 표현하는 방식(부호 비트에 따라 `+0` 또는 `-0`)
- *E* = `0`, *M* ≠ `0`
  - 서브노멀 값(subnormal number, denormalized number)을 표현: $(-1)^S \times 0.M \times 2^{-126}$
  - **정규화된 최솟값보다 크기가 작은 결과(언더플로우)를 표현할 때 사용**
  - implicit bit(`1.XXX` 형태의 `1`)가 없으므로 정규화된 수보다 정밀도가 낮음
  - 가장 작은 서브노멀 값보다도 크기가 작은 결과는 반올림되어 `±0`이 될 수 있음
- *E* = `1` ~ `254`, *M* = any value
  - 정규화된 수(normalized number)를 표현: $(-1)^S \times 1.M \times 2^{E - 127}$
  - 일반적인 부동소수점 값을 저장할 때 사용
- *E* = `255`, *M* = `0`
  - 무한대(`±∞`, 부호 비트에 따라 `+∞` 또는 `-∞`)
  - **연산 결과가 최댓값을 초과(오버플로우)하거나 0이 아닌 수를 0으로 나눈 경우의 결과**
- *E* = `255`, *M* ≠ `0`
  - `NaN` (not a number)
  - 정의되지 않은 연산 결과로 인해 숫자가 아닌 결과가 반환된 경우(e.g., `0 / 0`, `∞ - ∞`, etc.)

---

## Data Types and Sizes (Cont'd - 27)

### 단정도 부동소수점의 정규화된 값 ($(-1)^S \times 1.M \times 2^{E - 127}$)의 크기 범위

- *E* = `254`, *M* = `1111111...111` (23 bits)
  - 절댓값이 가장 큰 정규화된 값: `±3.4028235 × 10³⁸` (`FLT_MAX`)
- *E* = `1`, *M* = `0000000...000` (23 bits)
  - 절댓값이 가장 작은 정규화된 값: `±1.17549435 × 10⁻³⁸` (`FLT_MIN`)

### 단정도 부동소수점의 서브노멀 값 ($(-1)^S \times 0.M \times 2^{-126}$)의 크기 범위

- *E* = `0`, *M* = `1111111...111` (23 bits)
  - 절댓값이 가장 큰 서브노멀 값: `±1.17549421 × 10⁻³⁸`
- *E* = `0`, *M* = `0000000...001` (맨 마지막 비트만 1)
  - 절댓값이 가장 작은 서브노멀 값: `±1.40129846 × 10⁻⁴⁵`
- 부호는 *S*로 결정(*S* = `0`이면 양수, `1`이면 음수)

---

## Data Types and Sizes (Cont'd - 28)

### 배정도 부동소수점 (Double-Precision Floating-Point)

![center](img/10-double-precision.png)

$$(-1)^S \times 1.M \times 2^{E - 1023}$$

- **8 bytes**로 실수를 표현하는 방식
- 부호부(*S*, sign) **1 bit**, 지수부(*E*, exponent) **11 bits**, 가수부(*M*, mantissa) **52 bits**
- 실수를 2진수로 바꾼 뒤 `1.xxx × 2ⁿ` 형태로 **정규화**하여 각 부분에 저장
- 가수부는 52 bits이지만 implicit bit를 포함해 **53 bits의 정밀도**를 가짐

---

## Data Types and Sizes (Cont'd - 29)

- e.g., 배정도 부동소수점을 사용해 `37.25`를 표현한 예

```text
- Integer Part                             : 10 0101
- Fractional Part                          :      01
- Fixed-Point Representation               : 10 0101.01
- Normalized Floating-Point Representation :       1.0010 101 × 2⁵
- IEEE 754 Floating-Point Representation   : (1). S:              0
                                             (2). E:  100 0000 0100
                                             (3). M:       001 0101
                                           : 0100 0000 0100 0010 1010 .... 0000
```

---

## Data Types and Sizes (Cont'd - 30)

### 배정도 부동소수점의 미리 정의된 형태

- *E* = `0`, *M* = `0`
  - 부동소수점에서 **0**(`±0`)을 표현하는 방식(부호 비트에 따라 `+0` 또는 `-0`)
- *E* = `0`, *M* ≠ `0`
  - 서브노멀 값(subnormal number, denormalized number)을 표현: $(-1)^S \times 0.M \times 2^{-1022}$
  - **정규화된 최솟값보다 크기가 작은 결과(언더플로우)를 표현할 때 사용**
  - **implicit bit**가 없으므로 정규화된 수보다 정밀도가 낮음
  - 가장 작은 서브노멀 값보다도 크기가 작은 결과는 반올림되어 `±0`이 될 수 있음
- *E* = `1` ~ `2046`, *M* = any value
  - 정규화된 수(normalized number)를 표현: $(-1)^S \times 1.M \times 2^{E - 1023}$
  - 일반적인 부동소수점 값을 저장할 때 사용
- *E* = `2047`, *M* = `0`
  - 무한대(`±∞`, 부호 비트에 따라 `+∞` 또는 `-∞`)
  - **연산 결과가 최댓값을 초과(오버플로우)하거나 0이 아닌 수를 0으로 나눈 경우의 결과**
- *E* = `2047`, *M* ≠ `0`
  - `NaN` (not a number)
  - 정의되지 않은 연산 결과로 인해 숫자가 아닌 결과가 반환된 경우(e.g., `0 / 0`, `∞ - ∞`, etc.)

---

## Data Types and Sizes (Cont'd - 31)

### 배정도 부동소수점의 정규화된 값 ($(-1)^S \times 1.M \times 2^{E - 1023}$)의 크기 범위

- *E* = `2046`, *M* = `111111...111` (52 bits)
  - 절댓값이 가장 큰 정규화된 값: `±1.7976931348623157 × 10³⁰⁸` (`DBL_MAX`)
- *E* = `1`, *M* = `000000...000` (52 bits)
  - 절댓값이 가장 작은 정규화된 값: `±2.2250738585072014 × 10⁻³⁰⁸` (`DBL_MIN`)

### 배정도 부동소수점의 서브노멀 값 ($(-1)^S \times 0.M \times 2^{-1022}$)의 크기 범위

- *E* = `0`, *M* = `111111...111` (52 bits)
  - 절댓값이 가장 큰 서브노멀 값: `±2.2250738585072009 × 10⁻³⁰⁸`
- *E* = `0`, *M* = `000000...001` (맨 마지막 비트만 1)
  - 절댓값이 가장 작은 서브노멀 값: `±4.9406564584124654 × 10⁻³²⁴`
- 부호는 *S*로 결정(*S* = `0`이면 양수, `1`이면 음수)

---

## Data Types and Sizes (Cont'd - 32)

![center](img/11-floating-point-number-line.png)

---

## Data Types and Sizes (Cont'd - 33)

### 상황 별 실수 타입 데이터 표현

#### 고정소수점

- 소수 자릿수와 반올림 규칙이 정해진 경우(e.g., 금액 계산, FPU가 없는 마이크로컨트롤러)
  - 표현 단위의 정수배가 아닌 값에는 양자화 오차가 발생
  - 표현 범위를 넓히려면 비트 수를 늘려야 함

#### 단정도 부동소수점

- 메모리 사용량과 정밀도를 절충하는 방법
  - 연산 성능은 하드웨어와 구현에 따라 달라짐

#### 배정도 부동소수점

- 단정도 부동소수점보다 **높은 정밀도**를 필요로 하거나, 단정도 부동소수점으로 표현할 수 없는 값을 표현해야 할 경우
  - 연산 성능은 하드웨어와 구현에 따라 달라짐

---

## Data Types and Sizes (Cont'd - 34)

### `float` 타입 오차 재현 - 1

[//]: # "INCLUDE: ./c/02/src/07_float_example1.c"

```text
A single-precision only has about 7 decimal digits of precision.
f1:  9999876.0, f2: 99998768.0
```

---

## Data Types and Sizes (Cont'd - 35)

### `float` 타입 오차 재현 - 2

[//]: # "INCLUDE: ./c/02/src/08_float_example2.c"

```text
Float type's mantissa has 24 bits (including the hidden bit).
f3: 16777216.0, f4: 16777216.0, f5: 16777216.0, f6: 16777218.0
```

---

## Data Types and Sizes (Cont'd - 36)

### `float` 타입 오차 재현 - 3

[//]: # "INCLUDE: ./c/02/src/09_float_example3.c"

```text
27.1 (may be simply 271/10) cannot be expressed as 2^n.
With precision 6: 27.100000, with precision 8: 27.10000038
```

---

## Data Types and Sizes (Cont'd - 37)

### 실수 값 비교

[//]: # "INCLUDE: ./c/02/src/10_compare_float1.c"

- `0.3f + 0.4f`와 `0.7f`는 반올림 오차로 서로 다른 `float` 값이 되어 `a != b`가 출력됨
- 실수 값 비교 시 **오차를 고려해야 함**

---

## Data Types and Sizes (Cont'd - 38)

- 기계 엡실론(machine epsilon): `1.0`과 `1.0`보다 큰 가장 작은 표현 가능 값의 차이
  - `float`: 1.19 × 10⁻⁷(`FLT_EPSILON`, `float.h`), `double`: 2.22 × 10⁻¹⁶(`DBL_EPSILON`)
- 실제 계산에서는 오차가 누적되므로 허용 오차를 기계 엡실론보다 크게 잡음
  - e.g., `float`는 `1e-5`, `double`은 `1e-12` ~ `1e-14`

---

## Data Types and Sizes (Cont'd - 39)

### 엡실론을 사용한 올바른 실수 값 비교

[//]: # "INCLUDE: ./c/02/src/11_compare_float2.c"

---

## Data Types and Sizes (Cont'd - 40)

### The Patriot Missile Failure

![center](img/12-patriot-missile-failure.png)

> On February 25, 1991, during the Gulf War, an American Patriot Missile battery in Dharan, Saudi Arabia, failed to track and intercept an incoming Iraqi Scud missile.
> The Scud struck an American Army barracks, killing 28 soldiers and injuring around 100 other people.
> It turns out that the cause was *an inaccurate calculation of the time since boot due to computer arithmetic errors*.

---

## Data Types and Sizes (Cont'd - 41)

- 시스템은 0.1초마다 증가하는 tick 수에 `0.1`을 곱해 경과 시간을 계산
- `0.1`을 24비트 고정소수점(소수부만 있는 `0.xxx` 형식)으로 저장
  1. `0.1`을 2진수로 바꾸면 `0.0001 1001 1001 1001 ...` (순환 소수)
  2. 24비트로 자르면 `0.0001 1001 1001 1001 1001 1001`
  3. tick마다의 오차는 약 `0.0000 0000 0000 0000 0000 0000 1001 ...`₂ ≈ 9.5 × 10⁻⁸초
  4. 100시간 연속 가동 후 누적 오차는 약 0.34초
- 스커드 미사일의 속도는 초당 약 1,676 m
  - **0.34초 동안 미사일은 약 570 m를 이동하므로 추적 범위를 벗어남**

---

## Constants

### 정수 타입 상수 - 접두사

- 기본 진법은 10진법이며, 접두사를 사용해 8진법 또는 16진법 표현 가능

| Prefix      | Meaning               | Base | Example  |
| ----------- | --------------------- | ---- | -------- |
| (none)      | Decimal (base 10)     | 10   | `123`    |
| `0`         | Octal (base 8)        | 8    | `0755`   |
| `0x` / `0X` | Hexadecimal (base 16) | 16   | `0x1A3F` |

---

## Constants (Cont'd - 1)

### 정수 타입 상수 - 접미사

- 접미사가 없는 정수 상수의 타입은 `int`(값이 크면 `long` 등), 접미사로 타입 지정 가능
  - `long` 타입 표현 시 소문자 `l`은 숫자 `1`과 비슷하므로, 혼동 방지를 위해 **대문자 `L` 사용 권장**

| Suffix                                         | Type            | Description                               | Example |
| ---------------------------------------------- | --------------- | ----------------------------------------- | ------- |
| (none)                                         | `int`           | Default type                              | `123`   |
| `U` / `u`                                      | `unsigned int`  | Unsigned integer type                     | `123U`  |
| `L` / `l`                                      | `long`          | Same or wider range than the default type | `123L`  |
| `UL` / `ul` / `Ul` / `uL` / `LU` / `lu` / etc. | `unsigned long` | Order-independent; case mixing permitted  | `123UL` |

---

## Constants (Cont'd - 2)

### 실수 타입 상수

- 접미사가 없는 실수 상수의 타입은 `double`, 접미사로 타입 지정 가능
  - `long double` 타입 표현 시 소문자 `l`은 숫자 `1`과 비슷하므로, 혼동 방지를 위해 **대문자 `L` 사용 권장**

| Suffix    | Type          | Description                       | Example |
| --------- | ------------- | --------------------------------- | ------- |
| (none)    | `double`      | Default type                      | `3.14`  |
| `f` / `F` | `float`       | Single-precision floating point   | `3.14f` |
| `l` / `L` | `long double` | Extended-precision floating point | `3.14L` |

---

## Constants (Cont'd - 3)

### 문자 상수

- `'A'`, `'1'`, `'\n'`처럼 작은따옴표로 감싼 문자 하나
- **C에서 문자 상수의 타입은 `int`**
  - 값은 문자 인코딩(e.g., ASCII, EBCDIC)에 정의된 정수

#### 문자 상수 사용 시 주의사항

- 문자 표현 시 반드시 문자 상수를 쓸 것

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 25 --to 26 --no-comment"

- 1번 문장의 `'A'`는 시스템의 문자 인코딩에 맞는 값이 됨
  - ASCII 시스템에서는 `0x41`(`65`), EBCDIC 시스템에서는 `0xC1`(`193`)
- **2번 문장은 ASCII 시스템에서만 `'A'`를 의미함**
  - EBCDIC 시스템에서 `65`는 다른 문자이므로 이식성이 없음

---

## Constants (Cont'd - 4)

### 이스케이프 시퀀스 - 터미널 동작 제어

![center h:120](img/13-constants.png)

| Escape Sequence | Meaning             | ASCII Code (Decimal) |
| --------------- | ------------------- | -------------------- |
| `\a`            | Bell (alert)        | `7`                  |
| `\b`            | Backspace           | `8`                  |
| `\f`            | Form feed           | `12`                 |
| `\n`            | Newline (line feed) | `10`                 |
| `\r`            | Carriage return     | `13`                 |
| `\t`            | Horizontal tab      | `9`                  |
| `\v`            | Vertical tab        | `11`                 |

---

## Constants (Cont'd - 5)

### 이스케이프 시퀀스 - 문자 리터럴 (Character Literal) 표현

| Escape Sequence | Meaning        | ASCII Code (Decimal) |
| --------------- | -------------- | -------------------- |
| `\\`            | Backslash      | `92`                 |
| `\'`            | Single quote   | `39`                 |
| `\"`            | Double quote   | `34`                 |
| `\?`            | Question mark  | `63`                 |
| `\0`            | Null character | `0`                  |

---

## Constants (Cont'd - 6)

- 이스케이프 시퀀스 형태의 문자 리터럴 출력

[//]: # "INCLUDE: ./c/02/src/12_escape_sequence_literal.c"

```text
This is a backslash: \, single quote: ', double quote: ", question mark: ?
Null character in the middle
'
|
??!
```

---

## Constants (Cont'd - 7)

### 이스케이프 시퀀스 - 숫자 리터럴 표현

- 문자 코드 값을 8진수 또는 16진수로 직접 지정하는 표기
- `o`는 8진수 숫자(`0-7`), `h`는 16진수 숫자(`0-9`, `a-f`, `A-F`)

| Escape Sequence | Meaning                    | ASCII Code (Decimal) |
| --------------- | -------------------------- | -------------------- |
| `\ooo`          | Octal value (e.g., `\132`) | up to `255` (`\377`) |
| `\xhh`          | Hex value (e.g., `\x41`)   | up to `255` (`\xFF`) |

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 34 --to 44 --no-comment"

---

## Constants (Cont'd - 8)

### 상수 표현식 (Constant Expressions)

- 상수 표현식: 상수만으로 구성되어 컴파일 시점(compile time)에 값이 결정되는 표현식
  - 변수의 값은 실행 시점(runtime)에 결정되므로 상수 표현식에 쓸 수 없음
- 배열 크기처럼 상수 표현식이 필요한 위치가 있음

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 48 --to 52 --no-comment"

---

## Constants (Cont'd - 9)

### 문자열 상수 (String Constants or String Literals)

- 큰따옴표로 감싼 0개 이상의 문자
  - e.g., `"Hello"`, `""`(빈 문자열)
- 문자열 안의 큰따옴표는 이스케이프 시퀀스 `\"`로 표현
- 문자열 상수는 끝에 널 문자(`'\0'`)가 붙은 `char` 배열로 저장됨
  - 길이가 `SIZE`인 문자열을 저장하려면 `char` 배열의 크기가 `SIZE + 1` 이상이어야 함
- `'x'`와 `"x"`는 **다름**
  - `'x'`: 값이 정수인 문자 상수
  - `"x"`: `'x'`, `'\0'` 두 문자로 이루어진 문자열 상수
- 이웃한 문자열 상수는 컴파일 시 하나의 문자열로 연결됨

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 60 --to 64 --no-comment"

---

## Constants (Cont'd - 10)

- 문자열 길이를 계산하는 `strlen` 함수
  - 문자열의 **널 문자**를 활용하여 문자열 길이 계산

[//]: # "INCLUDE: ./c/02/src/13_strlen.c"

---

## Constants (Cont'd - 11)

- 표준 함수 `strlen`(`string.h`)을 사용한 문자열 길이 계산
  - 문자열 길이는 **널 문자를 제외한 문자 개수**

[//]: # "INCLUDE: ./c/02/src/14_strlen_example.c"

---

## Constants (Cont'd - 12)

### 열거 상수 (Enumeration Constants)

- 키워드 `enum`으로 이름 붙은 정수 상수 여러 개를 한 번에 선언
- 값을 지정하지 않은 이름의 값
  1. 첫 번째 이름이면 `0`
  2. 그 외에는 바로 앞 이름의 값 + 1
- 이름은 서로 달라야 하지만 값은 같아도 됨

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 73 --to 85 --no-comment"

---

## Declarations

### 변수 선언

- 변수는 선언과 동시에 **초기화**(initialization)할 수 있음
- 초기화 구문(initialization syntax)

```text
declarator = initializer;  ← NB: '=' is not an assignment operator
```

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 91 --to 100 --no-comment"

---

## Declarations (Cont'd)

### 지역 변수 선언

- 자동 변수(automatic variable)는 초기화자가 없으면 **불확정 값**(indeterminate value)을 가짐
- 자동 변수(배열·구조체 제외)의 초기화자에는 변수가 포함된 표현식도 사용 가능
  - C89에서 배열·구조체의 초기화자 목록은 상수 표현식이어야 함

### 외부 변수 선언

- 외부 변수는 초기화자가 없으면 **0으로 초기화됨**
- 외부 변수의 초기화자에는 **상수 표현식**만 사용 가능

### 한정사 `const`

- `const`로 선언한 객체는 **값을 바꿀 수 없음**(대입하면 컴파일 오류)
- 배열 매개변수에 `const`를 붙이면 함수가 배열 원소를 바꾸지 않음을 나타냄

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 114 --to 116 --no-comment"

---

## Arithmetic Operators

### 산술 연산자 (Arithmetic Operators)

- 이항 `+`, `-` 연산자는 `*`, `/`, `%` 연산자보다 우선순위가 낮음
- 단항 `+`, `-` 연산자는 이항 산술 연산자보다 우선순위가 높음

| Operator | Description    | Example | Result | Associativity |
| -------- | -------------- | ------- | ------ | ------------- |
| `+`      | Addition       | `5 + 3` | `8`    | Left-to-right |
| `-`      | Subtraction    | `5 - 3` | `2`    | Left-to-right |
| `*`      | Multiplication | `5 * 3` | `15`   | Left-to-right |
| `/`      | Division       | `6 / 3` | `2`    | Left-to-right |
| `%`      | Modulus        | `7 % 4` | `3`    | Left-to-right |

---

## Arithmetic Operators (Cont'd - 1)

### 나눗셈 연산

- 정수끼리의 나눗셈 결과는 **소수 부분을 버린 몫**
  - e.g., `7 / 4` → `1`
- 피연산자 중 음수가 있으면 몫을 버리는 방향이 **구현 정의**(C89)
  - e.g., `-111 / 10` 결과는 `-11`(0 방향) 또는 `-12`(음의 무한대 방향)
    - `-111`을 `(-11 * 10) + (-1)` 또는 `(-12 * 10) + (9)`로 해석
  - C99부터는 0 방향으로 버리도록 고정됨

---

## Arithmetic Operators (Cont'd - 2)

### 나머지 연산

- `%`는 두 정수를 나눈 **나머지**를 반환
  - e.g., `7 % 4` → `3`
- `%`의 두 피연산자는 **정수 타입이어야 함**
  - `float`, `double` 타입에는 사용할 수 없음
- 피연산자 중 음수가 있으면 나머지의 부호는 **구현 정의**(C89)
  - ANSI C는 `b`가 `0`이 아니면 항상 `(a / b) * b + a % b == a`를 보장
  - e.g., `-111 % 10` 결과는 `-1` 또는 `9`
    - 몫 `a / b`가 `-11`이면 나머지 `a % b`는 `-1`
    - 몫 `a / b`가 `-12`이면 나머지 `a % b`는 `9`

---

## Relational and Logical Operators

### 관계 연산자 (Relational Operators)

- 관계 연산자는 산술 연산자보다 **우선순위가 낮음**
  - 다음 표현식 `idx < size - 1`은 `idx < (size - 1)`로 평가됨

| Operator | Description              | Example  | Associativity |
| -------- | ------------------------ | -------- | ------------- |
| `==`     | Equal to                 | `a == b` | Left-to-right |
| `!=`     | Not equal to             | `a != b` | Left-to-right |
| `<`      | Less than                | `a < b`  | Left-to-right |
| `>`      | Greater than             | `a > b`  | Left-to-right |
| `<=`     | Less than or equal to    | `a <= b` | Left-to-right |
| `>=`     | Greater than or equal to | `a >= b` | Left-to-right |

---

## Relational and Logical Operators (Cont'd - 1)

### 논리 연산자 (Logical Operators)

- 논리 연산자는 관계 연산자보다 우선순위가 낮음

| Operator | Description | Example                                    | Associativity |
| -------- | ----------- | ------------------------------------------ | ------------- |
| `&&`     | Logical and | `c >= '0' && c <= '9'`                     | Left-to-right |
| `⎮⎮`     | Logical or  | `(c == ' ') ⎮⎮ (c == '\n') ⎮⎮ (c == '\t')` | Left-to-right |

#### Short-Circuit Evaluation (SCE) 적용

- 논리 연산자로 연결된 표현식은 왼쪽부터 평가하며, 결과가 정해지면 즉시 평가를 멈춤
  - `&&`: 왼쪽 항이 거짓이면 오른쪽 항을 평가하지 않고 전체를 거짓(`0`)으로 결정
  - `⎮⎮`: 왼쪽 항이 참이면 오른쪽 항을 평가하지 않고 전체를 참(`1`)으로 결정
  - e.g., `i < lim - 1 && (c = getchar()) != EOF`는 배열이 가득 차면 `getchar`를 호출하지 않음

---

## Relational and Logical Operators (Cont'd - 2)

### 관계 / 논리 연산의 평가 결과

- 관계·논리 연산의 결과는 항상 `int` 타입의 `0`(거짓) 또는 `1`(참)
- `if`, `while`, `for` 등의 조건 표현식은 **`0`이면 거짓, 그 외 값은 참**으로 처리
- 부정 연산자 `!`는 `0`이 아닌 피연산자를 `0`으로, `0`을 `1`로 바꿈

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 128 --to 130 --no-comment"

---

## Type Conversions

- 한 연산의 피연산자 타입이 서로 다르면 공통 타입으로 변환한 뒤 연산함
  - e.g., `1 + 2.3`에서 정수 `1`은 `double` 값 `1.0`으로 변환됨
- 정보 손실이 없는 변환(좁은 타입 → 넓은 타입)은 자동으로 일어남
- 정보가 손실될 수 있는 변환(e.g., `double` → `int`)도 허용되나 컴파일러가 경고할 수 있음

### 자동 타입 변환 (Implicit Conversion, Automatic Conversion)

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 254 --to 256 --no-comment"

---

## Type Conversions (Cont'd - 1)

- `char`가 `int`로 변환되어 계산되는 성질을 이용해 숫자 문자열을 정수로 바꾸는 `atoi` 함수
  - `s[i] - '0'`: 숫자 문자를 그 숫자 값으로 변환

[//]: # "INCLUDE: ./c/02/src/15_atoi.c"

---

## Type Conversions (Cont'd - 2)

- 표준 함수 `atoi`(`stdlib.h`)로 숫자 문자열 `"12345"`를 정수로 변환

[//]: # "INCLUDE: ./c/02/src/16_atoi_example.c"

---

## Type Conversions (Cont'd - 3)

- 대문자를 소문자로 바꾸는 `tolower` 함수(ASCII 전용)
  - ASCII에서 대문자와 소문자는 각각 연속되어 있고 `'a' - 'A'`만큼 떨어져 있음
  - EBCDIC처럼 알파벳이 연속되지 않은 인코딩에서는 동작하지 않음

[//]: # "INCLUDE: ./c/02/src/17_tolower.c"

---

## Type Conversions (Cont'd - 4)

- 표준 함수 `tolower`(`ctype.h`)로 대문자 `'A'`를 소문자로 변환
  - 표준 라이브러리 구현은 문자 인코딩과 무관하게 동작함

[//]: # "INCLUDE: ./c/02/src/18_tolower_example.c"

---

## Type Conversions (Cont'd - 5)

### ANSI C (C89) §3.2.1.1 — "Characters and Integers"

> A char, a short int, or an int bit-field, or their signed or unsigned varieties, or an object that has enumeration type, may be used in an expression wherever an int or unsigned int may be used. If an int can represent all values of the original type, the value is converted to an int; otherwise it is converted to an unsigned int. These are called the integral promotions.

- 정수 승격(integral promotion): `int`보다 작은 정수 타입 피연산자를 연산 전에 바꾸는 변환
  - 변환 결과: `int` 또는 `unsigned int`
  1. 원래 타입의 모든 값을 `int`로 표현할 수 있으면 `int`로 변환
  2. 그렇지 않으면 `unsigned int`로 변환

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 216 --to 224 --no-comment"

---

## Type Conversions (Cont'd - 6)

### ANSI C (C89) §3.2.1.5 — "Usual Arithmetic Conversions"

- 이항 연산자의 두 피연산자가 서로 다른 산술 타입이면 아래 순서로 공통 타입을 결정
- 실수 타입 규칙
  1. 하나라도 `long double`이면 둘 다 `long double`
  2. 아니면 하나라도 `double`이면 둘 다 `double`
  3. 아니면 하나라도 `float`이면 둘 다 `float`
- 정수 타입 규칙(두 피연산자에 정수 승격을 먼저 적용)
  1. 하나라도 `unsigned long`이면 둘 다 `unsigned long`
  2. 아니면 `long`과 `unsigned int`의 조합일 때, `long`이 `unsigned int`의 모든 값을 표현하면 둘 다 `long`, 아니면 둘 다 `unsigned long`
  3. 아니면 하나라도 `long`이면 둘 다 `long`
  4. 아니면 하나라도 `unsigned int`이면 둘 다 `unsigned int`
  5. 아니면 둘 다 `int`
- 부호 타입 값이 무부호 타입으로 변환되면 음수는 큰 양수가 됨(e.g., 4바이트 `int`의 `-1` → `4294967295`)

---

## Type Conversions (Cont'd - 7)

- 산술 타입 변환 규칙의 적용 결과는 데이터 모델에 따라 달라질 수 있음
  - x86-64 Linux(LP64)에서 실행하면 `i + 0U = 4294967295`, `l < u` 출력

[//]: # "INCLUDE: ./c/02/src/19_type_conversion.c"

---

## Type Conversions (Cont'd - 8)

### 대입에서의 암묵적 타입 변환

- 대입 연산의 두 피연산자 타입이 다르면 오른쪽 값이 왼쪽 *lvalue*의 타입으로 변환됨
  - 실수 타입 → 정수 타입: 소수 부분을 버림
  - `double` → `float`: 정밀도가 부족하면 반올림되어 오차가 생김
  - 정수 값이 대상 정수 타입의 범위를 벗어나면 무부호 대상은 2ⁿ으로 나눈 나머지, 부호 대상은 구현 정의

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 275 --to 282 --no-comment"

---

## Type Conversions (Cont'd - 9)

### 명시적 타입 변환 (Explicit Conversion)

- 캐스트(cast): `(type) expression` 형태로 `expression`의 값을 `type`으로 변환
  - `(type)`은 캐스트 연산자(cast operator)이며, 다른 단항 연산자처럼 오른쪽에서 왼쪽으로 결합
- 변환 의도를 코드에 명시함
- 컴파일러는 암묵적 변환의 정보 손실에 경고를 낼 수 있음(e.g., GCC `-Wconversion`)
  - **캐스트는 의도한 변환으로 보고 경고하지 않음**

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 263 --to 265 --no-comment"

---

## Type Conversions (Cont'd - 10)

### ANSI C (C89) §3.3.2.2 — "Function Calls"

> If the expression that denotes the called function has a type that does not include a prototype, the integral promotions are performed on each argument and arguments that have type float are promoted to double. These are called the default argument promotions.

- 기본 전달인자 승격(default argument promotions): 정수 승격 + `float` → `double` 변환
- 적용 대상
  - 원형(prototype) 없이 선언된 함수에 넘기는 전달인자
  - 가변 전달인자 함수(e.g., `printf`)의 `...`에 해당하는 전달인자
- 따라서 `printf`의 `%f`는 `float`과 `double`을 모두 출력함

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 237 --to 244 --no-comment"

---

## Type Conversions (Cont'd - 11)

- TCPL의 의사 난수 함수 `rand`, `srand` 구현
  - `next`는 `unsigned long`이므로 곱셈 결과가 범위를 넘어도 2ⁿ으로 나눈 나머지로 계산됨
  - 반환 전 `unsigned int`로 캐스트한 뒤 `0` ~ `32767` 범위로 줄임

[//]: # "INCLUDE: ./c/02/src/20_random.c"

---

## Type Conversions (Cont'd - 12)

- 표준 함수 `rand`, `srand`(`stdlib.h`)를 사용한 난수 생성
  - 같은 `seed`로 시작하면 항상 같은 수열이 생성됨(아래 결과는 x86-64 Linux glibc 기준)

[//]: # "INCLUDE: ./c/02/src/21_random_example.c"

---

## Increment and Decrement Operators

### 전위 증감 연산자 (Prefix Increment and Decrement Operators)

| Operator | Description                | Example | Associativity |
| -------- | -------------------------- | ------- | ------------- |
| `++`     | Increments the value first | `++i`   | Right-to-left |
| `--`     | Decrements the value first | `--i`   | Right-to-left |

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 139 --to 141 --no-comment"

---

## Increment and Decrement Operators (Cont'd - 1)

### 후위 증감 연산자 (Postfix Increment and Decrement Operators)

| Operator | Description                           | Example | Associativity |
| -------- | ------------------------------------- | ------- | ------------- |
| `++`     | Uses the value first, then increments | `i++`   | Right-to-left |
| `--`     | Uses the value first, then decrements | `i--`   | Right-to-left |

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 148 --to 151 --no-comment"

---

## Increment and Decrement Operators (Cont'd - 2)

- 전위·후위 증가 연산자의 동작 차이
  - 증가는 둘 다 일어나며, **표현식의 값**이 증가 전 값(후위)인지 증가 후 값(전위)인지가 다름

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 158 --to 163 --no-comment"

---

## Increment and Decrement Operators (Cont'd - 3)

- 후위 증가 연산자를 활용해 문자열에서 특정 문자를 모두 제거하는 `squeeze` 함수

[//]: # "INCLUDE: ./c/02/src/22_squeeze.c"

---

## Increment and Decrement Operators (Cont'd - 4)

- 문자열 뒤에 다른 문자열을 연결하는 `strcat` 함수(`s`의 크기가 충분해야 함)

[//]: # "INCLUDE: ./c/02/src/23_strcat.c"

---

## Increment and Decrement Operators (Cont'd - 5)

- `strcat` 함수를 사용한 두 문자열 연결

[//]: # "INCLUDE: ./c/02/src/24_strcat_example.c"

---

## Bitwise Operators

### 비트 연산자 (Bitwise Operators)

| Operator | Description                         | Example  | Associativity |
| -------- | ----------------------------------- | -------- | ------------- |
| `&`      | Bitwise AND                         | `a & b`  | Left-to-right |
| `⎮`      | Bitwise OR                          | `a ⎮ b`  | Left-to-right |
| `^`      | Bitwise XOR                         | `a ^ b`  | Left-to-right |
| `<<`     | Left shift (logical)                | `a << b` | Left-to-right |
| `>>`     | Right shift (logical or arithmetic) | `a >> b` | Left-to-right |
| `~`      | One's complement (bitwise NOT)      | `~a`     | Right-to-left |

- 비트 연산자는 피연산자의 각 비트에 연산을 수행하며, **피연산자는 정수 타입이어야 함**
  - 실수 타입 피연산자는 사용 불가
  - `char`, `short` 타입 피연산자는 **정수 승격으로 `int` 타입이 된 뒤 연산됨**
- 이동 연산(`<<`, `>>`)의 오른쪽 피연산자는 **0 이상이고 왼쪽 피연산자의 비트 수 미만**이어야 함
  - **음수이거나 비트 수 이상이면 미정의 동작**(e.g., 32비트 `int`에서 `1 << 32`)

---

## Bitwise Operators (Cont'd - 1)

- 왼쪽 이동은 비트를 왼쪽으로 옮기고 비워진 오른쪽 비트를 `0`으로 채움
  - **부호 타입 정수의 왼쪽 이동 결과가 표현 범위를 넘으면 미정의 동작**
- 오른쪽 이동은 비트를 오른쪽으로 옮기며, 비워진 왼쪽 비트는 **왼쪽 피연산자의 타입과 값에 따라 다름**
  - 무부호 타입: 항상 `0`으로 채움(논리 이동)
  - 음수인 부호 타입: **구현 정의**(GCC는 부호 비트로 채우는 산술 이동)

[//]: # "INCLUDE: ./c/02/src/25_bit.c"

---

## Bitwise Operators (Cont'd - 2)

- 비트 연산자를 활용한 비트 마스킹

[//]: # "INCLUDE: ./c/02/src/26_bit_mask.c"

---

## Bitwise Operators (Cont'd - 3)

- 비트 위치 `p`부터 오른쪽으로 `n`개의 비트를 꺼내는 `getbits` 함수(가장 오른쪽 비트가 0번)

[//]: # "INCLUDE: ./c/02/src/27_getbits.c"

```text
x: 0110 1101 (binary)
p: 4         (decimal)
n: 3         (decimal)

1. p + 1 - n = 2
2. x >> 2 = 0001 1011
3. ~0 << n = 1111 1111 1111 1111 1111 1111 1111 1000
4. ~(1111 1111 1111 1111 1111 1111 1111 1000)
   = 0000 0000 0000 0000 0000 0000 0000 0111
```

---

## Assignment Operators and Expressions

### 대입 연산자 (Assignment Operators)

- 대입 연산자에는 단순 대입 연산자(`=`)와 복합 대입 연산자(`op=`)가 있음
  - `exp1 op= exp2`는 `exp1 = (exp1) op (exp2)`와 같으나 `exp1`을 한 번만 평가
- 복합 대입 연산자의 `op`에 올 수 있는 이항 연산자
  - `+`, `-`, `*`, `/`, `%`, `>>`, `<<`, `&`, `^`, `⎮`
  - **관계 연산자, 논리 연산자, 단항 연산자(`~`, `!`)는 사용 불가**
- 왼쪽 피연산자가 길고 복잡할 때 같은 표현을 두 번 쓰지 않아도 됨

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 177 --to 178 --no-comment"

---

## Assignment Operators and Expressions (Cont'd - 1)

- **대입 연산자는 산술 연산자보다 우선순위가 낮으므로 `exp2` 전체가 먼저 계산됨**

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 194 --to 198 --no-comment"

- **대입 연산자는 관계 연산자보다 우선순위가 낮음**

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 202 --to 206 --no-comment"

---

## Assignment Operators and Expressions (Cont'd - 2)

- 복합 대입 연산자 `>>=`를 사용해 값이 1인 비트의 개수를 세는 `bitcount` 함수

[//]: # "INCLUDE: ./c/02/src/28_bitcount1.c"

---

## Assignment Operators and Expressions (Cont'd - 3)

- 개선된 `bitcount` 함수
  - `x &= (x - 1)`은 가장 오른쪽의 1 비트를 지우므로 1인 비트 수만큼만 반복

[//]: # "INCLUDE: ./c/02/src/29_bitcount2.c"

---

## Conditional Expressions

### 삼항 연산자 (Ternary Operator)

- 형태: `condition ? expr_if_true : expr_if_false`
  - `condition`을 먼저 평가하여 `0`이 아니면 `expr_if_true`, `0`이면 `expr_if_false`만 평가
- 결과의 타입은 두 피연산자에 산술 타입 변환 규칙을 적용해 결정

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 293 --to 296 --no-comment"

- `if-else`와 달리 표현식이므로 표현식이 올 수 있는 곳이라면 어디든 사용 가능

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 300 --to 307 --no-comment"

---

## Conditional Expressions (Cont'd)

- 삼항 연산자를 활용한 형식화된 숫자 출력

[//]: # "INCLUDE: ./c/02/src/30_ternary_example.c"

---

## Precedence and Order of Evaluation

> `()` in `f(x)` is an **operator**, not just syntax — it does appear in the precedence table.
> `(a + b)` in an expression is **not an operator**, but a **syntax rule** — it controls parsing order, not operator precedence directly.

![center](img/14-precedence-and-order-of-evaluation.png)

---

## Precedence and Order of Evaluation (Cont'd - 1)

### 연산자의 우선순위 (Precedence)와 결합 방향 (Associativity) 적용 규칙

1. 결합되지 않은 표현식 중 우선순위가 가장 높은 연산자의 표현식을 먼저 선택
2. 선택한 연산자의 결합 방향에 따라 해당 표현식을 결합
3. 결합되지 않은 표현식이 2개 이상이면 1단계부터 반복
4. 모든 연산이 결합되면 최종 표현식을 평가

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 318 --to 331 --no-comment"

---

## Precedence and Order of Evaluation (Cont'd - 2)

### 평가 순서 (Evaluation Order)

- 피연산자의 값을 계산(evaluation)하고 부수 효과(side effect)를 일으키는 순서
  - 부수 효과: 값 계산 외에 객체의 값을 바꾸거나 입출력을 수행하는 효과(e.g., `++i`, 대입, `printf` 호출)

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 343 --to 344 --no-comment"

- **대부분의 연산자는 피연산자 평가 순서가 미지정**(unspecified, 표준이 여러 결과를 허용하고 구현이 선택)
  - 같은 코드라도 컴파일러에 따라 결과가 다를 수 있음
- 시퀀스 포인트(sequence point): 그 이전의 부수 효과가 모두 완료되는 실행 지점
  - e.g., 문장 끝의 `;`, `&&`의 왼쪽 피연산자 평가 직후
  - 두 시퀀스 포인트 사이에서 같은 객체를 두 번 이상 수정하거나, 수정하면서 다른 용도로 읽으면 미정의 동작
- 평가 순서가 정해진 연산자: `&&`, `⎮⎮`, 쉼표 연산자(`,`), 조건 연산자(`?:`)

---

## Precedence and Order of Evaluation (Cont'd - 3)

### 평가 순서가 보장되지 않는 경우 1

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 363 --to 369 --no-comment"

---

## Precedence and Order of Evaluation (Cont'd - 4)

### 평가 순서가 보장되지 않는 경우 2

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 388 --to 393 --no-comment"

---

## Precedence and Order of Evaluation (Cont'd - 5)

### 평가 순서가 보장되지 않는 경우 3

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 401 --to 405 --no-comment"

---

## Precedence and Order of Evaluation (Cont'd - 6)

### 평가 순서가 보장되지 않는 경우 4

[//]: # "INCLUDE: ./c/02/src/_snippet.c --from 414 --to 419 --no-comment"

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §2 — "Types, Operators and Expressions"
- ANSI C (C89) §3.2.1.1 — "Characters and Integers"
- ANSI C (C89) §3.2.1.5 — "Usual Arithmetic Conversions"
- ANSI C (C89) §3.3.2.2 — "Function Calls"
- **IEEE 754 (Wikipedia)**: [https://en.wikipedia.org/wiki/IEEE_754](https://en.wikipedia.org/wiki/IEEE_754)
- **The Patriot Missile Failure (Douglas N. Arnold)**: [https://www-users.cse.umn.edu/~arnold/disasters/patriot.html](https://www-users.cse.umn.edu/~arnold/disasters/patriot.html)
