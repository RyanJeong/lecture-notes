<!-- _class: lead -->

# 객체지향프로그래밍

## 예외 처리 (Exception Handling)

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Try-Catch Block

- 런타임 예외는 논리 오류의 한 종류이지만, **프로그램 지속성(fault tolerance) 관점에서 차이**가 있음:
  - 논리 오류(e.g., 잘못된 알고리즘)는 프로그램의 잘못된 동작을 초래하지만 **중단 없이 계속 실행됨**
  - **처리되지 않은 예외는 `std::terminate()`를 호출해 프로그램을 종료함**
- Try-catch 블록을 사용하면 예외가 발생해도 프로그램이 중단되지 않도록 처리(handling) 가능
  - 두 개의 절(clauses)로 구성됨
    - `try` 절 안에는 예외가 발생할 수 있는 문장들을 작성
    - `catch` 절 안에는 발생한 예외를 처리할 수 있는 문장들을 작성
  - **`try` 절 내부에서 발생한 예외는 처리될 수 있음**

![center](img/00-Figure_14_1.png)

---

## Try-Catch Block (Cont'd - 1)

- `try` 블록 안에서 발생한 예외는 **예외와 연관된 `catch` 블록**에서 처리할 수 있음
  - 발생된 모든 예외는 **타입**을 갖고 있으며, `catch` 블록은 매개변수 자리에 **처리할 예외 타입**을 표현
- `try` 절에서 예외가 발생하면, `catch` 절 블록들을 순차적으로 검색
  - `catch` 블록은 **여러 개 사용 가능**
- 검색 과정에서 **예외 타입과 일치하거나 호환되는 매개변수를 가진 `catch` 블록**을 찾아 제어를 넘김
  - 예외 발생 지점 이후의 문장은 실행될 수 없음

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 6 --to 16 --no-comment"

---

## Try-Catch Block (Cont'd - 2)

### `throw expression`

- 예외를 발생하는 연산자로, 값 또는 객체를 `catch` 절로 전달함
  - 이때 표현식의 값 또는 객체는 **예외 객체**이며, 런타임 시스템은 예외 객체를 **예외 저장소**에 할당
  - `catch` 블록의 매개변수로 전달되는 것은 **예외 객체**임
- 예외의 타입은 `expression` 평가 결과의 타입이 됨

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 20 --to 34 --no-comment"

---

## Try-Catch Block (Cont'd - 3)

### `throw`

- 현재 처리 중인 예외를 **재전달**하는 표현식
  - 처리 중인 예외가 없는 상태에서 사용하면 `std::terminate()` 호출
  - `throw expression`은 예외를 발생시키고자 하는 모든 곳에서 사용 가능

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 38 --to 47 --no-comment"

---

## Try-Catch Block (Cont'd - 4)

### Try-Catch 세 가지 형태 - 1. Try-Catch 블록이 호출된 함수 안에 존재

![center](img/01-Figure_14_3.png)

---

## Try-Catch Block (Cont'd - 5)

[//]: # "INCLUDE: ./cpp/08/src/00_try-catch1.cc"

---

## Try-Catch Block (Cont'd - 6)

### Try-Catch 세 가지 형태 - 2. 호출된 함수의 `try` 블록 내에서 호출한 함수에서 예외 발생

![center](img/02-Figure_14_4.png)

- 예외가 발생하는 부분과 예외를 처리하는 부분이 분리된 형태
  - 주로 외부 함수를 사용해야 하는 경우

---

## Try-Catch Block (Cont'd - 7)

[//]: # "INCLUDE: ./cpp/08/src/01_try-catch2.cc"

---

## Try-Catch Block (Cont'd - 8)

### Try-Catch 세 가지 형태 - 3. 호출된, 그리고 호출할 함수 양쪽에 존재하는 Try-Catch 블록

![center](img/03-Figure_14_5.png)

---

## Try-Catch Block (Cont'd - 9)

### Try-Catch 2번 형태와 3번 형태의 차이

- 2번 형태는 호출한 함수에서 예외 발생 시 즉시 함수 호출 측으로 예외를 전달
- 3번 형태는 호출한 함수에서 발생한 예외를 호출한 함수의 `catch` 절에서 **전처리** 후 함수 호출 측으로 예외 재전달

[//]: # "INCLUDE: ./cpp/08/src/02_try-catch3.cc --to 15"

---

## Try-Catch Block (Cont'd - 10)

[//]: # "INCLUDE: ./cpp/08/src/02_try-catch3.cc --from 17"

---

## `throw` 문장의 위치

![center](img/04-Figure_14_6.png)

### 직접적 감지 (Direct Enclosure)

- `throw` 문장이 `try` 절에 포함된 경우
  - 해당 `try` 절의 `catch` 절을 검색

### 간접적 감지 (Indirect Enclosure)

- `try` 블록에서 호출한 함수 내에 `throw` 문장이 사용된 경우
  - 함수 호출 스택을 거슬러 올라가 **자신을 포함하는 `try` 절의 `catch` 절**을 검색

---

## 감춰진 `throw` 문장

- 라이브러리 또는 외부 함수는 대부분 구현이 감춰져 있으며, 헤더 파일 내 함수 선언만 공개되어 있음
- 헤더 파일은 해당 함수의 **예외 발생 가능성**을 명시함
  - `noexcept`는 예외 지정자(exception specifier)로, 함수가 예외를 외부로 전파하지 않음을 컴파일러에게 알림

![center](img/05-Figure_14_operator_new.png)

---

## 다중 `catch` 절

![center](img/06-Figure_14_7.png)

- 예외를 `catch` 절에서 받으려면 `throw` 문의 표현식 타입과 `catch` 블록 매개변수 타입이 일치해야 함
- 줄임표(ellipsis, `...`)를 사용하면 **모든 종류의 예외를 처리할 수 있는 `catch` 블록을 사용할 수 있음**

---

## 다중 `catch` 절 (Cont'd)

- 줄임표를 사용해 모든 타입 예외를 포착하는 예시

[//]: # "INCLUDE: ./cpp/08/src/03_try-catch4.cc"

---

## 예외 전파 (Exception Propagation)

![center](img/07-Figure_14_8.png)

- 예외 발생은 반드시 try-catch 블록에서 발생하진 않음
  - **예외는 함수 안의 어느 곳에서든 발생시킬 수 있음**
- 예외 발생 시 **자신을 포함하는 `try` 절을 발견할 때까지** 함수 호출 스택을 거슬러 올라감
  - **전파된 예외를 `main` 함수에서 처리하지 못하면 프로그램은 중단됨**
  - `main` 함수에서 처리되지 못한 예외는 런타임 시스템으로 전달되어 종료됨

---

## 예외 전파 (Exception Propagation) (Cont'd)

- 전파되는 예외가 처리되지 못한 예시

[//]: # "INCLUDE: ./cpp/08/src/04_try-catch5.cc"

---

## 예외 전달 (Rethrowing an Exception)

- 예외 발생 지점에서 해당 예외를 처리하지 않고 다른 지점에서 처리하는 예외 전파 응용 형태
  - 대표적인 활용 예시는 예외 처리 전 **전처리**가 요구되는 경우

[//]: # "INCLUDE: ./cpp/08/src/05_throwing.cc --to 16"

---

## 예외 전달 (Rethrowing an Exception) (Cont'd)

[//]: # "INCLUDE: ./cpp/08/src/05_throwing.cc --from 18"

---

## 예외 사양 (Exception Specification)

- 함수 선언 시 해당 함수의 예외 발생 가능성을 표현

### Any Exception

[//]: # "INCLUDE: ./cpp/08/src/exception.hpp --from 4 --to 4 --no-comment"

- 일반적인 함수 헤더는 예외 사양을 표현하지 않은 상태이며, 예외 발생 여부는 불확실함
- 이러한 함수는 예외를 발생할 수도, 안 할 수도 있음

### Pre-defined Exceptions

[//]: # "INCLUDE: ./cpp/08/src/exception.hpp --from 8 --to 10 --no-comment"

- 함수의 발생 가능한 예외의 타입을 열거하여 표현(동적 예외 사양, dynamic exception specification)
  - **C++11부터 사용 중단 권고(deprecated), C++17에서 제거**되었으므로 새 코드에서는 사용하지 않음

---

## 예외 사양 (Exception Specification) (Cont'd)

### No Exception

[//]: # "INCLUDE: ./cpp/08/src/exception.hpp --from 14 --to 15 --no-comment"

- 함수가 예외를 외부로 전파하지 않음을 표현하며, 컴파일러가 예외 전파용 코드를 생략할 수 있음
  - `noexcept` 함수에서 예외가 빠져나가려 하면 `std::terminate()`가 호출되어 프로그램 종료
  - `throw()`도 같은 의미이지만 C++11부터 사용 중단 권고(deprecated)

[//]: # "INCLUDE: ./cpp/08/src/06_noexcept.cc"

---

## 스택 풀기 (Stack Unwinding)

- 예외가 발생했을 때, 그 예외를 처리할 수 있는 `catch` 절을 찾기 위해 함수 호출 스택을 역순으로 거슬러 올라감
  - 현재 실행 중인 함수는 중단되고, **스택 프레임을 역순으로 제거**
  - 각 스택 프레임 제거 시 그 함수 내 지역 객체의 소멸자 호출
  - 예외를 처리할 수 있는 `catch` 절 발견 시 스택 풀기 중단

### Memory Layout

- 런타임 시스템은 프로그램 실행 시 네 개의 프로그램 메모리 영역을 사용함

| Memory Area                      | Purpose                              | Features                                                                     |
| -------------------------------- | ------------------------------------ | ---------------------------------------------------------------------------- |
| **Code Memory (Program Memory)** | Stores executable instructions       | Contains compiled machine code executed by the CPU                           |
| **Static Memory**                | Stores global and static variables   | Lifetime spans the entire program execution                                  |
| **Stack Memory**                 | Stores function call data            | Managed as LIFO; **holds parameters, local variables, and return addresses** |
| **Heap Memory**                  | Stores dynamically allocated objects | Lifetime controlled manually by allocation and deallocation                  |

---

## 스택 풀기 (Stack Unwinding) (Cont'd - 1)

### 함수 호출 스택이 쌓이는 과정

- 각 함수 호출마다 하나의 스택 프레임이 함수 호출 스택에 추가됨
- 스택 프레임은 매개변수 값, 지역 변수 값, 상위 호출 함수의 복귀 주소를 저장하는 단위

![center](img/08-Figure_14_9.png)

---

## 스택 풀기 (Stack Unwinding) (Cont'd - 2)

### 스택 풀기 과정

![center](img/09-Figure_14_10.png)

---

## 클래스 예외 처리

- 예외는 클래스의 멤버 함수 내에서도 발생시킬 수 있음

### 소멸자에서의 예외 처리

- C++11 이후 소멸자는 기본적으로 암묵적 `noexcept`
- 스택 풀기 중 소멸자에서 예외가 전파되면 `std::terminate()` 호출
- 소멸자를 명시적으로 `noexcept(false)`로 선언할 수 있지만 예외 전파는 지양

### 생성자에서의 예외 처리

- 생성자는 예외가 발생할 수 있음
- 생성자가 완료되기 전에 예외가 발생하면 해당 객체의 소멸자는 호출되지 않음
- 이미 생성이 끝난 기반 클래스와 데이터 멤버의 소멸자는 역순으로 호출됨
- 생성자 본문에서 직접 획득한 자원은 RAII 객체로 관리해야 누수를 방지할 수 있음

---

## 클래스 예외 처리 (Cont'd - 1)

### 생성 실패 시 정리 개념

- 컴파일러와 런타임은 완전히 생성된 하위 객체를 추적해 예외 발생 시 역순으로 소멸
- 구체적인 자료구조와 함수 이름은 구현에 따라 다름

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 54 --to 60 --no-comment"
[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 64 --to 71 --no-comment"

---

## 클래스 예외 처리 (Cont'd - 2)

### 생성자 완료 여부를 설명하는 의사 코드

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 75 --to 79 --no-comment"

- 생성자가 정상 종료된 객체만 완전한 객체로 취급됨
- 생성자에서 예외가 발생하면 완전한 객체가 생성되지 않음

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 83 --to 89 --no-comment"

---

## 클래스 예외 처리 (Cont'd - 3)

### 스택 메모리 멤버를 사용하는 객체의 생성자 완료

![center](img/10-Figure_14_11.png)

---

## 클래스 예외 처리 (Cont'd - 4)

### 스택 메모리 멤버를 사용하는 객체의 생성자 미완료

![center](img/11-Figure_14_12.png)

- **스택 풀기**를 통해 멤버 자동 정리

---

## 클래스 예외 처리 (Cont'd - 5)

### 힙 메모리 멤버를 사용하는 객체의 생성자 완료

![center](img/12-Figure_14_13.png)

---

## 클래스 예외 처리 (Cont'd - 6)

### 힙 메모리 멤버를 사용하는 객체의 생성자 미완료

![center](img/13-Figure_14_14.png)

- **스택 풀기**에서는 스택 메모리만 정리되며, **힙 메모리** 누수가 발생

---

## 클래스 예외 처리 (Cont'd - 7)

### 힙 메모리 멤버를 사용하는 객체의 생성자 미완료 보완: 스마트 포인터

![center](img/14-Figure_14_15.png)

---

## 클래스 예외 처리 (Cont'd - 8)

### Function-try 블록

![center](img/15-Figure_14_16.png)

- Try-catch 블록의 `try` 절을 함수의 블록으로 사용하는 형태
- 생성자에 function-try 블록 사용 시 **초기화 목록 단계에서 발생한 예외를 포착할 수 있음**
  - 생성자 본문 안의 try-catch 블록은 초기화 목록 단계에서 발생한 예외를 포착할 수 없음
- 생성자의 function-try 블록 `catch` 절은 예외를 삼킬 수 없음
  - `catch` 절 끝에 도달하면 같은 예외가 **자동으로 재전달됨**
  - 오류 기록, 다른 예외로의 변환 용도로 사용

---

## 클래스 예외 처리 (Cont'd - 9)

### Function-try 블록: 암묵적 재전달

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 93 --to 113 --no-comment"

---

## 클래스 예외 처리 (Cont'd - 10)

### Function-try 블록: 명시적 재전달

[//]: # "INCLUDE: ./cpp/08/src/_snippet.cc --from 117 --to 137 --no-comment"

---

## 표준 예외 클래스

![center](img/16-Figure_14_17.png)

- 모든 표준 예외 클래스는 `std::exception`을 직접 또는 간접적으로 상속함
- 예외 타입에 따라 서로 다른 표준 예외 클래스 제공

---

## 표준 예외 클래스 (Cont'd - 1)

### `std::exception` 클래스의 `public` 인터페이스

[//]: # "INCLUDE: ./cpp/08/src/std_exception.hpp"

- 주요 멤버 함수로는 `what()`이 있음
  - 예외 정보를 반환하는 가상 함수
  - 파생 클래스는 이를 오버라이딩하여 구체적인 예외 정보 제공

---

## 표준 예외 클래스 (Cont'd - 2)

### 사용자 정의 예외 클래스

[//]: # "INCLUDE: ./cpp/08/src/my_exception.hpp"

---

## 표준 예외 클래스 (Cont'd - 3)

### 사용자 정의 예외 클래스 사용 예

[//]: # "INCLUDE: ./cpp/08/src/07_my_exception.cc"

---

## 참고 자료 (References)

- C++ Programming: An Object-Oriented Approach (Forouzan & Gilberg, 2019) §14 — "Exception Handling"
- C++14 (ISO/IEC 14882:2014) §15.2 — "Constructors and destructors"
- C++14 (ISO/IEC 14882:2014) §15.3 — "Handling an exception"
- C++14 (ISO/IEC 14882:2014) §15.4 — "Exception specifications"
- C++14 (ISO/IEC 14882:2014) §15.5.1 — "The std::terminate() function"
- C++14 (ISO/IEC 14882:2014) §D.4 — "Dynamic exception specifications"
- C++14 (ISO/IEC 14882:2014) §18.8 — "Exception handling"
