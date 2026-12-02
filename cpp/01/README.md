<!-- _class: lead -->

# 객체지향프로그래밍

## C++ 기초

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Hello, World

### C

[//]: # "INCLUDE: ./c/01/src/00_hello_world.c"

---

## Hello, World (Cont'd)

### C++

[//]: # "INCLUDE: ./cpp/01/src/00_hello_world.cc"

---

## C vs C++

### Coding Conventions

| Item                 | C (K&R style)               | C++ (Google C++ Style Guide) |
| -------------------- | --------------------------- | --------------------------------------------------------------------------------- |
| Indentation          | 4 spaces                    | 2 spaces                                                                          |
| Function brace style | Opening brace on a new line | Opening brace on the same line as function signature                              |
| Function names       | `snake_case`                | `PascalCase` for **all functions** (free functions + methods)                     |
| Variable names       | `snake_case`                | `snake_case` (same as C)                                                          |
| Pointer style        | `int *ptr;`                 | `int* ptr;`                                                                       |
| Header files         | `<stdio.h>`                 | `<iostream>`, `<string>` (no `.h` extension)                                      |
| Comment style        | `/* block */`               | `// line` (preferred), `/* block */`                                              |
| `main()` args        | `int main(void)`            | `int main()` recommended                                                          |
| Null pointer         | `NULL`                      | `nullptr` recommended                                                             |

---

## C vs C++ (Cont'd - 1)

### Declaration Position

- C89/C90은 블록 시작 시점에만 선언 허용(C99부터는 필요한 위치에서 선언 가능)
- C++는 필요한 위치에서 선언 가능
  - 변수 선언과 변수 사용 위치가 가까워 코드 가독성 증가
  - 객체 수명이 실제로 필요한 범위로 줄어듦

[//]: # "INCLUDE: ./cpp/01/src/01_dcl.cc"

---

## C vs C++ (Cont'd - 2)

### Boolean Type

- C는 0, 1과 같은 정수 값을 사용해 참과 거짓 표현
  - C99부터 `<stdbool.h>` 도입
- C++는 `bool` 타입과 `true`, `false` 리터럴을 사용해 참과 거짓 표현

[//]: # "INCLUDE: ./cpp/01/src/02_bool.cc"

---

## C vs C++ (Cont'd - 3)

### `struct` Keyword

- C는 선언 시 `struct` 키워드 필수
- C++는 선언 시 `struct` 키워드 생략 가능

[//]: # "INCLUDE: ./cpp/01/src/03_struct.cc"

---

## 이름 공간 (Namespace)

- 식별자(identifier)가 속한 이름 영역을 구분하기 위한 도구
- 식별자 중복으로 인한 컴파일 오류 예방 가능
- e.g., `std::cout`은 `cout` 객체가 `std`라는 이름 공간에 속해 있음을 의미

### 예시

- 두 개의 다른 이름 공간(`foo`, `bar`)을 사용해 `Qux()` 정의

[//]: # "INCLUDE: ./cpp/01/src/04_namespace.cc"

---

## 이름 공간 (Namespace) (Cont'd - 1)

### 범위 지정 연산자 (`::`, Scope Resolution Operator)

- 이름 공간에 감춰진 식별자를 지정해 사용할 수 있음

[//]: # "INCLUDE: ./cpp/01/src/header1.hpp"
[//]: # "INCLUDE: ./cpp/01/src/header2.hpp"

---

## 이름 공간 (Namespace) (Cont'd - 2)

### 범위 지정 연산자를 생략할 수 있는 경우

[//]: # "INCLUDE: ./cpp/01/src/07_sro1.cc"

- `Func()`의 `Foo()`는 `header1` 이름 공간에 속함
  - `Foo()`는 곧 `header1::Foo()`를 의미

---

## 이름 공간 (Namespace) (Cont'd - 3)

### 범위 지정 연산자를 생략할 수 없는 경우

[//]: # "INCLUDE: ./cpp/01/src/08_sro2.cc"

- `header1` 이름 공간 안에서는 `header2`의 식별자가 직접 보이지 않음
  - `header2::Foo()`, `header2::Bar()`는 감춰진 상태
- `::`를 사용하면 다른 이름 공간에 속한 식별자를 명시적으로 지정해 사용 가능

---

## 이름 공간 (Namespace) (Cont'd - 4)

### `using` 선언과 `using` 지시어

- `using` 선언(using-declaration)은 특정 식별자를 범위 지정 연산자 없이 사용하도록 함

[//]: # "INCLUDE: ./cpp/01/src/09_using1.cc"

- `using` 지시어(using-directive)는 이름 공간의 모든 식별자를 범위 지정 연산자 없이 사용하도록 함

[//]: # "INCLUDE: ./cpp/01/src/10_using2.cc"

---

## 이름 공간 (Namespace) (Cont'd - 5)

### `using` 지시어 사용을 피해야 하는 이유

- `using` 지시어를 사용하면 **이름 공간을 사용하는 장점이 사라짐**
  - 식별자 충돌 가능성 증가

### 이름 없는 이름 공간 (Anonymous Namespace, Unnamed Namespace)

- C의 `static` 키워드와 같은 역할
  - 내부 연결성(internal linkage) 부여
  - 동일 번역 단위(translation unit)에서만 접근 가능

[//]: # "INCLUDE: ./cpp/01/src/11_anony_ns.cc"

---

## 이름 공간 (Namespace) (Cont'd - 6)

### 이름 없는 이름 공간을 사용한 헤더 파일

[//]: # "INCLUDE: ./cpp/01/src/anony_ns_error.hpp"
[//]: # "INCLUDE: ./cpp/01/src/13_anony_ns_foo.cc"
[//]: # "INCLUDE: ./cpp/01/src/14_anony_ns_bar.cc"

---

## 이름 공간 (Namespace) (Cont'd - 7)

### 문제가 발생하는 이유

- 이름 없는 이름 공간은 C의 `static`과 동일하며, 내부 연결성을 가짐
- 헤더 파일이 각 소스 파일에 포함될 때마다 독립적인 익명 이름 공간 생성
- `foo.cc`의 `Foo()`와 `bar.cc`에서 선언된 `Foo()`는 서로 다른 함수임
- 각 번역 단위는 자체적인 익명 이름 공간을 가지므로 다른 파일의 정의에 접근 불가

  ```text
  error: undefined reference to '(anonymous namespace)::Foo()'
  ```

> **Do not use unnamed namespaces in header files.**

---

## C++ 헤더 파일 명명 규칙

### C++ 표준 헤더

- C++의 표준 헤더는 `.h` 확장자를 사용하지 않음

[//]: # "INCLUDE: ./cpp/01/src/00_hello_world.cc --from 2 --to 3 --no-comment"

### C++에서의 C 표준 헤더

- C 헤더를 C++에서 사용할 때는 접두사 `c`를 붙이고 `.h` 제거
- C++ 스타일 C 헤더의 식별자는 `std` 이름 공간에 선언됨
  - e.g., `#include <stdio.h>` 선언 시 `printf()`
  - e.g., `#include <cstdio>` 선언 시 `std::printf()`
- **C++ 스타일 헤더 사용 권장**
  - 이름 공간 관리가 용이하고 C++ 표준 라이브러리와의 일관성 유지

---

## C++ 헤더 파일 명명 규칙 (Cont'd)

### C++에서의 C 표준 헤더 사용 예제 - Trigonometric Functions

![h:150 center](img/00-tri.png)

[//]: # "INCLUDE: ./cpp/01/src/15_trigonometric.cc"

---

## Input / Output

### 기본 데이터 입출력

[//]: # "INCLUDE: ./cpp/01/src/16_io1.cc"

---

## Input / Output (Cont'd - 1)

### C 문자열 입출력

[//]: # "INCLUDE: ./cpp/01/src/17_io2.cc"

---

## Input / Output (Cont'd - 2)

### 데이터 형식화 (Formatting Data)

- 조정자(manipulator)를 사용해 입출력 형식 제어

### 임시 조정자 (Temporary Manipulators)

[//]: # "INCLUDE: ./cpp/01/src/18_temp_man.cc"

---

## Input / Output (Cont'd - 3)

### 지속 입력 조정자 (Persistent Input Manipulators)

[//]: # "INCLUDE: ./cpp/01/src/19_in_man.cc"

---

## Input / Output (Cont'd - 4)

### 지속 출력 조정자 (Persistent Output Manipulators)

[//]: # "INCLUDE: ./cpp/01/src/20_out_man.cc"

---

## Input / Output (Cont'd - 5)

### 출력 정렬 조정자

[//]: # "INCLUDE: ./cpp/01/src/21_sort_man.cc"

---

## Input / Output (Cont'd - 6)

### 조정자 활용 구구단 출력 프로그램

[//]: # "INCLUDE: ./cpp/01/src/22_mul.cc"

---

## 동적 할당 (Dynamic Memory Allocation)

### 단일 객체 동적 할당과 해제 - `new`, `delete`

[//]: # "INCLUDE: ./cpp/01/src/23_new1.cc"

---

## 동적 할당 (Dynamic Memory Allocation) (Cont'd - 1)

### 배열 객체 동적 할당과 해제 - `new[]`, `delete[]`

- 단일 객체 동적 생성은 `new`, 배열 객체 동적 생성은 `new[]` 사용
- 단일 객체 동적 해제는 `delete`, 배열 객체 동적 해제는 `delete[]` 사용

[//]: # "INCLUDE: ./cpp/01/src/24_new2.cc"

```text
// new int
[  int  ]

// new int[5]: conceptual layout
[ int ][ int ][ int ][ int ][ int ]

// Implementations may store allocation metadata separately.
```

---

## 동적 할당 (Dynamic Memory Allocation) (Cont'd - 2)

### 1차원 배열 동적 할당

[//]: # "INCLUDE: ./cpp/01/src/25_new3.cc"

- 2차원 배열 동적 할당과 메모리 영역은 참조와 포인터 챕터에서 다룸

---

## 참조 (Reference)

- 기존 객체에 다른 이름(별칭, alias)을 붙이는 기능
- 선언 시 `&` 기호를 사용하며, **반드시 대상 객체로 초기화(binding)해야 함**
- 참조를 통한 읽기·쓰기는 대상 객체에 그대로 적용됨

[//]: # "INCLUDE: ./cpp/01/src/26_ref.cc"

- `ref += 5`는 `a += 5`와 같은 결과
- 참조의 세부 특징과 포인터와의 비교는 참조와 포인터 챕터에서 다룸

---

## 참조 (Reference) (Cont'd - 1)

### 함수 호출 방식 (Function Call Mechanism)

- C의 함수 호출 방식
  - 값에 의한 호출(call by value): 전달인자의 복사본을 전달하므로 원본은 바뀌지 않음
  - 주소에 의한 호출(call by address): 전달인자의 주소를 전달하고 간접 참조(`*`)로 원본 수정
- C++에 추가된 함수 호출 방식
  - 참조에 의한 호출(call by reference): 매개변수가 전달인자의 별칭이 되어 `&`, `*` 없이 원본 수정

---

## 참조 (Reference) (Cont'd - 2)

### C 함수 호출 방식

[//]: # "INCLUDE: ./cpp/01/src/27_function1.cc"

---

## 참조 (Reference) (Cont'd - 3)

### C++에 추가된 함수 호출 방식

[//]: # "INCLUDE: ./cpp/01/src/28_function2.cc"

- 수정하지 않는 매개변수는 `const T&`로 선언해 복사 없이 읽기 전용으로 전달

---

## 참고 자료 (References)

- **Google C++ Style Guide**: [https://google.github.io/styleguide/cppguide.html](https://google.github.io/styleguide/cppguide.html)
- **Input/output manipulators (cppreference)**: [https://en.cppreference.com/w/cpp/io/manip.html](https://en.cppreference.com/w/cpp/io/manip.html)
