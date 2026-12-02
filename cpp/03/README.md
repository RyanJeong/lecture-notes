<!-- _class: lead -->

# 객체지향프로그래밍

## 참조와 포인터

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 참조

- 이미 존재하는 객체에 새로운 별명 부여

![center](img/00-Figure_9_1.png)

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 3 --to 4 --no-comment"

- 참조는 복합 타입(compound type)
  - `score` 타입은 `int`
  - `r_score` 타입은 `int&`
- `T`가 타입일 때, `T&`는 `T` 타입 객체만 참조 가능

---

## 참조 (Cont'd - 1)

### 컴파일러의 참조 처리 절차

- 개념적으로 참조는 대상 객체를 가리키는 상수 포인터처럼 처리되며, 최적화 과정에서 불필요한 메모리 접근은 제거됨
  - 아래 단계는 이해를 돕기 위한 개념 예시이며 실제 컴파일러 동작은 구현에 따라 다름

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 142 --to 144 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 152 --to 155 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 163 --to 165 --no-comment"

---

## 참조 (Cont'd - 2)

### 참조 특징 1 - 참조는 반드시 대상이 있어야 함

- 포인터는 초기화 없이 선언하거나 `nullptr`를 가질 수 있지만, 참조는 선언과 동시에 초기화해야 함

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 173 --to 176 --from 180 --to 180 --from 184 --to 189 --no-comment"

---

## 참조 (Cont'd - 3)

### 참조 특징 2 - 참조 대상은 바꿀 수 없음

- 참조 대상은 상수 관계(constant relation)
  - `r_score = num`은 참조 대상을 바꾸지 않고 `score`에 `num`의 값을 대입

![center](img/01-Figure_9_2.png)

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 12 --to 15 --no-comment"

---

## 참조 (Cont'd - 4)

- 한 객체에 여러 개의 참조 지정 가능(참조 다중성, multiplicity)

![center](img/02-Figure_9_3.png)

- 반대로 한 참조는 반드시 하나의 대상만 참조 가능
  - 참조 선언에 사용된 대상과 상수 관계 형성

![center](img/03-Figure_9_4.png)

---

## 참조 (Cont'd - 5)

### 참조 특징 3 - 참조의 주소는 대상 객체의 주소

- 참조에 주소 연산자를 적용하면 대상 객체의 주소를 얻음
- 참조가 별도의 저장 공간을 차지하는지는 표준이 규정하지 않음(미지정, unspecified)

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 201 --to 215 --no-comment"

---

## 참조 (Cont'd - 6)

- 일반 참조는 *lvalue* 참조
  - 비상수 *lvalue* 참조는 *rvalue*에 바인딩 불가

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 21 --to 21 --no-comment"

- GCC 오류 메시지
  - `cannot bind non-const lvalue reference of type 'int&' to an rvalue of type 'int'`
- 상수 *lvalue* 참조는 *rvalue*에도 바인딩 가능
  - `const T&` 형태는 *lvalue*, *rvalue* 모두 참조 가능

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 27 --to 29 --no-comment"

- 리터럴 `200`에 바인딩할 때 임시 객체가 생성되며, 임시 객체의 수명은 `ref2`의 수명만큼 연장됨

---

## 참조 (Cont'd - 7)

### 참조에서의 `const` 한정자 적용법

![center](img/04-Figure_9_5.png)

---

## 참조 (Cont'd - 8)

| Case | Data Variable           | Reference Variable          | Status |
| ---- | ----------------------- | --------------------------- | ------ |
| 1    | `int name = 100;`       | `int& r_name = name;`       | Ok     |
| 2    | `const int name = 100;` | `int& r_name = name;`       | Error  |
| 3    | `int name = 100;`       | `const int& r_name = name;` | Ok     |
| 4    | `const int name = 100;` | `const int& r_name = name;` | Ok     |

- `Case 2`: 오류
  - 참조는 상수성이 없어 수정 가능한 상태이지만, 참조의 대상은 읽기 전용임(논리적 모순, 컴파일 오류)

---

## 참조 (Cont'd - 9)

### C++14 (ISO/IEC 14882:2014) §8.3.2 — "References"

> There shall be no references to references, no arrays of references, and no pointers to references.

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 229 --to 233 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 237 --to 239 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 243 --to 247 --no-comment"

---

## 참조 (Cont'd - 10)

### 배열 참조 (References to Arrays)

- 이미 실체화된 배열 전체를 대상으로 하는 참조
- **참조 선언자와 배열 이름을 괄호로 함께 묶어야 함**
  - 참조 선언자(`&`)는 배열 선언자(`[]`)보다 결합 우선순위가 낮음
  - `int& ref[2]`는 참조의 배열(금지), `int (&ref)[2]`는 배열 참조

[//]: # "INCLUDE: ./cpp/03/src/00_ref_arr.cc"

---

## Call by Reference

![center](img/05-Figure_9_6.png)

- 매개변수 작성 요령(Google C++ Style Guide 기준)
  - 읽기 전용 매개변수: `const T&`(`int`처럼 작은 기본 타입은 값 전달 `T`도 허용)
  - 함수가 수정해야 하는 매개변수: `T&`(널이 될 수 없음)
  - 생략 가능한(널을 허용하는) 출력 매개변수: `T*`

---

## Return by Reference

- 참조 반환 대상은 함수가 종료되어도 유효해야 함
- 댕글링 참조(dangling reference)가 발생하지 않도록 주의

[//]: # "INCLUDE: ./cpp/03/src/01_ret_by_ref.cc"

---

## Return by Reference (Cont'd - 1)

### 댕글링 참조 (Dangling Reference)

- 수명이 끝난 객체를 대상으로 하는 참조
- 대표적인 원인은 함수의 지역 객체를 참조로 반환하는 경우
  - 함수가 종료되면 지역 객체가 소멸하므로 반환된 참조를 사용하면 미정의 동작 발생

[//]: # "INCLUDE: ./cpp/03/src/02_dangling.cc"

---

## Return by Reference (Cont'd - 2)

### 댕글링 참조 예방법

- 호출자가 넘긴 객체(함수 종료 후에도 살아 있는 객체)를 참조로 반환

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 255 --to 255 --no-comment"

- 정적 저장 기간을 갖는 객체(`static` 지역 객체, 전역 객체)를 참조로 반환

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 260 --to 263 --no-comment"

---

## 포인터

- 객체 주소를 저장하는 변수

### 참조와 포인터의 비교

- 참조 특징
  - 반드시 선언 시 초기화자(initializer) **필수**
  - 한 번 초기화되면 다른 객체를 참조할 수 없음(상수 관계)
  - 널 상태는 없지만 객체 수명이 끝나면 댕글링 참조가 될 수 있음

- 포인터 특징
  - 선언 시 초기화자(initializer) 선택
  - 포인터는 여러 객체를 가리킬 수 있음
  - 포인터는 유효하지 않은 메모리를 가리킬 수 있음

---

## 포인터 (Cont'd - 1)

### 메모리의 주소

![center](img/06-Figure_9_7.png)

- 컴퓨터 메모리는 바이트의 연속
  - 컴퓨터의 메모리(RAM) 용량이 1 KB라면, 메모리는 $2^{10}$ 바이트로 구성됨
- 메모리 각 바이트는 주소가 있음
- 주소는 일반적으로 16진수로 표현

---

## 포인터 (Cont'd - 2)

### 객체의 주소

![center](img/07-Figure_9_8.png)

- 프로그램에서 실체화되는 각 객체들은 타입에 따라 필요한 만큼의 바이트를 차지
  - e.g., `char` 타입 객체는 1 바이트, `int` 타입 객체는 일반적으로 4 바이트
- $n$ 바이트 객체는 $n$개의 바이트 중 첫 바이트의 주소를 객체의 주소로 사용
- $n$개의 바이트 중 가장 낮은 메모리 주소

---

## 포인터 (Cont'd - 3)

### 포인터 타입과 포인터 변수

![center](img/08-Figure_9_9.png)

---

## 포인터 (Cont'd - 4)

### 포인터 특징

- 포인터 변수는 산술 리터럴을 가리킬 수 없음
  - 산술 리터럴은 주소를 갖지 않는 *rvalue*
  - 단, 문자열 리터럴은 읽기 전용 영역에 할당되므로 포인터로 가리킬 수 있음

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 38 --to 39 --no-comment"

- C++는 타입 안전성(type safety) 언어
  - C++ 포인터 변수는 **다른 타입 객체를 가리킬 수 없음**
  - C는 호환되지 않는 포인터 대입에 진단(GCC 기본값: 경고)만 요구하므로 컴파일될 수 있음

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 45 --to 48 --no-comment"

---

## 포인터 (Cont'd - 5)

### 포인터 단항 연산자

- 주소 연산자(`&`, address-of)
  - 객체의 주소 반환, 결합 방향은 오른쪽에서 왼쪽(←)
- 간접 참조 연산자(`*`, indirection)
  - 포인터 변수가 가리키는 주소의 객체 참조, 결합 방향은 오른쪽에서 왼쪽(←)

![center](img/09-Figure_9_10.png)

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 54 --to 56 --no-comment"

---

## 포인터 (Cont'd - 6)

### 문맥에 따른 `&` (Ampersand) 기호와 `*` (Asterisk) 기호의 쓰임

| Symbol | Type Definition | Unary Operator | Binary Operator |
| ------ | --------------- | -------------- | --------------- |
| `&`    | `T&`            | `&var`         | `var1 & var2`   |
| `*`    | `T*`            | `*var`         | `var1 * var2`   |

[//]: # "INCLUDE: ./cpp/03/src/03_ptr1.cc"

---

## 포인터 (Cont'd - 7)

### 포인터에서의 `const` 한정자 적용법

![center](img/10-Figure_9_11.png)

---

## 포인터 (Cont'd - 8)

| Case | Data Variable           | Pointer Variable             | Status |
| ---- | ----------------------- | ---------------------------- | ------ |
| 1    | `int name = 100;`       | `int* p_name = &name;`       | Ok     |
| 2    | `const int name = 100;` | `int* p_name = &name;`       | Error  |
| 3    | `int name = 100;`       | `const int* p_name = &name;` | Ok     |
| 4    | `const int name = 100;` | `const int* p_name = &name;` | Ok     |

- `Case 2`: 오류
  - 포인터를 통해 객체를 수정할 수 있어야 하지만, 가리키는 객체는 읽기 전용(논리적 모순, 컴파일 오류)

---

## 포인터 (Cont'd - 9)

### 상수 포인터와 포인터 상수 구분

![center](img/11-Figure_9_12.png)

- `const int* p_name = &name;`: 데이터가 상수(포인터 값 수정 가능)
- `int* const p_name = &name;`: 포인터 자체가 상수(데이터 수정 가능)
- `const int* const p_name = &name;`: 둘 다 상수(**데이터와 포인터 값 수정 불가**)

---

## 포인터 (Cont'd - 10)

### 포인터의 포인터

- 포인터 변수를 가리키는 복합 타입
- 포인터 변수 또한 객체이므로, 이를 가리키는 포인터 변수 또한 사용 가능

![center](img/12-Figure_9_13.png)

---

## 포인터 (Cont'd - 11)

### 널 포인터 (Pointer to Nowhere)

- 널 포인터 값을 저장한 포인터
- 널 포인터는 **어떤 객체나 함수도 가리키지 않음**
  - `nullptr`는 널 포인터 상수이며 특정 주소를 의미하지 않음
  - 널 포인터를 간접 참조하면 미정의 동작 발생
- `nullptr`는 boolean 문맥에서 `false`로 평가되므로, 조건문에서 포인터 유효성 검사에 활용될 수 있음

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 66 --to 76 --no-comment"

---

## 포인터 (Cont'd - 12)

### 제네릭 포인터 (Pointer to `void`)

- 모든 객체를 가리킬 수 있는 포인터 변수
- **간접 참조는 불가**

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 85 --to 90 --no-comment"

---

## Call by Address

![center](img/13-Figure_9_14.png)

---

## Return by Pointer

- 포인터 값이 가리키는 대상은 함수가 종료되어도 유효해야 함
- 댕글링 포인터(dangling pointer)가 발생하지 않도록 주의

[//]: # "INCLUDE: ./cpp/03/src/04_ret_by_ptr.cc"

---

## 배열과 포인터

- 배열 이름은 대부분의 표현식에서 첫 번째 요소를 가리키는 포인터로 변환됨
  - `T` 타입 길이가 $n$인 배열을 선언하면 `T` 타입 객체가 $n$개 연속 할당됨
  - e.g., `sizeof(int)`가 4이고 $n$이 5이면 총 20 바이트 사용

![center](img/14-Figure_9_15.png)

---

## 배열과 포인터 (Cont'd - 1)

### 주소 연산: `+`, `-`

![center](img/15-Figure_9_16.png)

---

## 배열과 포인터 (Cont'd - 2)

### 주소 연산: `++`, `--`

![center](img/16-Figure_9_17.png)

---

## 배열과 포인터 (Cont'd - 3)

### 주소 연산: `+=`, `-=`

![center](img/17-Figure_9_18.png)

---

## 배열과 포인터 (Cont'd - 4)

### 두 포인터 간 뺄셈

![center](img/18-Figure_9_19.png)

- 두 포인터 값의 상대적인 위치 비교에 사용하며, **두 포인터는 반드시 동일한 배열의 요소를 가리켜야 함**

---

## 배열과 포인터 (Cont'd - 5)

### 두 포인터 간 비교

![center](img/19-Figure_9_20.png)

- 두 포인터 값의 상대적인 위치 비교에 사용하며, **두 포인터는 반드시 동일한 배열의 요소를 가리켜야 함**

---

## 함수로의 배열 전달

[//]: # "INCLUDE: ./cpp/03/src/05_pass_arr.cc"

---

## 함수의 배열 반환

- 배열 객체의 시작 주소를 반환하는 함수
- **댕글링 포인터**가 발생하지 않도록 주의

[//]: # "INCLUDE: ./cpp/03/src/06_ret_arr.cc"

---

## 메모리 관리 (Memory Management)

![center](img/20-Figure_9_22.png)

---

## 메모리 관리 (Memory Management) (Cont'd - 1)

### 코드 영역 (Code Memory)

- 실행될 프로그램의 코드가 저장되는 영역
- 프로그램 실행 시 CPU는 코드 영역에 보관되어 있는 문장을 순차 실행
- 이 영역에는 객체가 저장될 수 없음(기계어 명령어 저장 영역)
- 프로그램 종료 시 코드 영역은 소멸됨

### 정적 영역 (Static Memory)

- 일반적인 실행 파일 구현은 정적 저장 기간 데이터를 여러 구역으로 구분
  - `.bss`: 0으로 초기화되는 전역 또는 정적 객체
  - `.data`: 명시적으로 초기화되는 전역 또는 정적 객체
  - `.rodata`: 문자열 리터럴 등 읽기 전용 데이터
- 전역 및 정적 객체는 프로그램 실행 시 생성되었다가 종료 시 소멸

---

## 메모리 관리 (Memory Management) (Cont'd - 2)

### 스택 영역 (Stack Memory)

![center](img/21-Figure_9_23.png)

---

## 메모리 관리 (Memory Management) (Cont'd - 3)

### 스택 영역 특징

- 지역 객체 혹은 함수의 매개변수가 보관되는 영역
- LIFO(Last-In, First-Out) 구조
  - 함수 호출 순서의 역순으로 지역 객체와 매개변수가 해제되므로 적합한 구조
- 지역 객체 혹은 함수의 매개변수는 수명에 따라 자동으로 생성 또는 소멸이 됨

### 스택 영역 한계

- 스택 영역의 지역 변수는 컴파일 시점에 이름이 확정되어야 함
  - 프로그래머가 런타임에 이름 없는 객체를 명시적으로 스택에 할당하는 것은 불가(힙 영역의 `new`와 대비)
- 스택 영역 객체의 크기는 컴파일 시점에 결정되어야 함
  - 단일 객체(scalar object)는 타입으로부터 크기 결정
  - 배열 객체(array object)는 타입과 상수 길이를 통해 크기 결정

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 100 --to 104 --no-comment"

---

## 메모리 관리 (Memory Management) (Cont'd - 4)

### 힙 영역 (Heap Memory)

- 런타임에 동적 생성된 객체가 보관되는 영역
- **동적 할당된 객체는 이름 없는 객체**
  - 동적 할당된 이름 없는 객체는 **스택 영역 객체**의 도움(e.g., 포인터)을 받아 간접적으로 사용

![center](img/22-Figure_9_24.png)

---

## 동적 할당 연산자 (`new`, `delete`)

![center h:240](img/23-Figure_9_25.png)

- C++의 기본 연산자(built-in operators)
- 단항 연산자이며, 결합 방향은 오른쪽에서 왼쪽(←)

| Name            | Operator   | Expression     |
| --------------- | ---------- | -------------- |
| Allocate Object | `new`      | `new T`        |
| Allocate Array  | `new[]`    | `new T[SIZE]`  |
| Delete Object   | `delete`   | `delete ptr`   |
| Delete Array    | `delete[]` | `delete[] ptr` |

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 1)

### `new` 연산자

- 힙 영역에 객체 생성 시 사용하는 연산자
- 클래스 타입 객체를 동적 생성하면 생성자가 호출됨
- 단일 객체는 `new`, 배열 객체는 `new[]` 사용
- 메모리 누수가 발생하지 않도록 사용에 유의할 것

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 110 --to 113 --no-comment"

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 2)

### `delete` 연산자

- 힙 영역에 동적 생성된 객체 소멸 시 사용하는 연산자
- 동적 생성된 클래스 타입 객체를 소멸하면 소멸자가 호출됨
- 단일 객체는 `delete`, 배열 객체는 `delete[]` 사용
- 아래 경우는 미정의 동작(undefined behavior)

[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 119 --to 121 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 127 --to 129 --no-comment"
[//]: # "INCLUDE: ./cpp/03/src/_snippet.cc --from 135 --to 136 --no-comment"

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 3)

### 1차원 배열 동적 할당

![center](img/24-Figure_9_26.png)

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 4)

### 1차원 배열 동적 할당 예제

[//]: # "INCLUDE: ./cpp/03/src/07_dynamic.cc"

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 5)

### 2차원 배열 동적 할당 - 행의 크기가 고정, 열의 크기가 가변일 때

![center](img/25-Figure_9_27.png)

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 6)

### 2차원 배열 동적 할당 예제 - 행의 크기가 고정, 열의 크기가 가변일 때

[//]: # "INCLUDE: ./cpp/03/src/08_new_del.cc --from 2 --to 18 --no-comment"

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 7)

### 2차원 배열 동적 할당 - 행의 크기, 열의 크기가 가변일 때

![center](img/26-Figure_9_28.png)

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 8)

### 2차원 배열 동적 할당 예제 - 행의 크기, 열의 크기가 가변일 때

[//]: # "INCLUDE: ./cpp/03/src/08_new_del.cc --from 22 --to 40 --no-comment"

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 9)

- 래기드(ragged): 각 행마다 서로 다른 길이의 1차원 배열을 가리키는 경우
- 파스칼 삼각형(Pascal's triangle)
  - 래기드 배열의 한 형태:
  - $x + y$ 형태의 이항식을 $n$ 제곱하여 전개하였을 때의 계수(coefficients)를 표현한 것

![center h:450](img/27-Figure_A_Pascal_Triangle.png)

---

## 동적 할당 연산자 (`new`, `delete`) (Cont'd - 10)

[//]: # "INCLUDE: ./cpp/03/src/09_pascal.cc"

---

## 참고 자료 (References)

- C++ Programming: An Object-Oriented Approach (Forouzan & Gilberg, 2019) §9 — "References, Pointers, and Memory Management"
- C++14 (ISO/IEC 14882:2014) §8.3.2 — "References"
- C++14 (ISO/IEC 14882:2014) §12.2 — "Temporary objects"
- **Google C++ Style Guide — Inputs and Outputs**: [https://google.github.io/styleguide/cppguide.html#Inputs_and_Outputs](https://google.github.io/styleguide/cppguide.html#Inputs_and_Outputs)
