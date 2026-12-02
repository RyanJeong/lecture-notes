<!-- _class: lead -->

# 객체지향프로그래밍

## 클래스와 생성자

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 타입과 인스턴스

- 타입(type)을 이용한 인스턴스(instance, `class`로부터 생성된 객체) 생성
- 타입: 추상화된 것, 인스턴스: 타입을 실체화한 것
  - e.g., **개**: 동물 분류 **타입**, **내 반려견**: 실체이므로 **인스턴스**
- 하나의 타입으로부터 여러 개의 객체 생성 가능한 일대다(one-to-many) 관계

![center](img/00-Figure_7_1.png)

---

## 추상화 (Abstraction)

- 현실 세계 객체에서 문제 해결에 필요한 특징만 모델링
- 불필요한 세부 사항을 제외하고 객체의 속성(attribute)과 행위(behavior) 추출
  - **내 반려견**의 속성: **품종**, **나이**, **체중**
  - **내 반려견**의 행위: **짖기**, **뛰기**, **먹기**

![center](img/01-Figure_A.png)

---

## 클래스 (Class)

- 현실 세계 객체를 추상화한 속성과 행위를 프로그래밍 언어로 표현
- C++에서 제공하는 **사용자 정의 타입**
  - 일반 타입으로부터 실체화한 객체: 변수
  - **클래스 타입으로부터 실체화한 객체: 인스턴스**
- 속성: 데이터 멤버(data members)로 표현
- 행위: 멤버 함수(member functions)로 표현

![center](img/02-Figure_7_2.png)

---

## 클래스 정의

- 헤더(header), 본문(body), 세미콜론(`;`) 세 부분 구분
- 헤더: `class CLASS_NAME` 형태, 클래스 타입 선언 시 사용

[//]: # "INCLUDE: ./cpp/02/src/cls_circle.hpp --from 5 --to 6 --no-comment"

- 클래스 정의 시 클래스 헤더 뒤 본문(block)에 데이터 멤버와 멤버 함수 작성
- 세미콜론: 클래스 정의를 마치는 구분자(delimiter)

[//]: # "INCLUDE: ./cpp/02/src/cls_circle.hpp --from 10 --to 19 --no-comment"

---

## 접근 지정자 (Access Specifiers)

![center h:170](img/03-Figure_7_4.png)

- 접근 지정자(access modifiers)라고도 불림
- 데이터 멤버와 멤버 함수에 대한 접근 권한 설정
  - 클래스의 기본 멤버 접근 지정자: `private`
  - `private` 멤버: 같은 클래스의 멤버와 프렌드에서 접근 가능

| Modifier    | Access from the same class | Access from the subclass | Access from anywhere |
| ----------- | -------------------------- | ------------------------ | -------------------- |
| `private`   | Yes                        | **No**                   | **No**               |
| `protected` | Yes                        | Yes                      | **No**               |
| `public`    | Yes                        | Yes                      | Yes                  |

---

## 멤버 함수 (Method) 정의

- 클래스 정의 시 멤버 함수를 같이 정의

[//]: # "INCLUDE: ./cpp/02/src/00_cls_circle_impl.cc --from 2 --to 9 --no-comment"

- `::` 연산자를 사용해 클래스 외부에서 정의
  - **클래스 내 선언된 멤버 함수와 멤버 변수: 해당 클래스의 이름 공간 안에 속함**

[//]: # "INCLUDE: ./cpp/02/src/01_cls_circle.cc --from 4 --to 4 --no-comment"

---

## 클래스와 인스턴스 사용 예제

- 객체가 사용할 수 있는 멤버: `public` 접근 지정자가 사용된 식별자 `set_radius`, `get_radius`
- 멤버 사용: 멤버 선택 연산자(`.`, member selection operator) 사용(e.g., `circle.get_radius()`)
- 객체: `private` 멤버에 직접 접근 불가하나 멤버 함수를 통한 간접 접근 가능

[//]: # "INCLUDE: ./cpp/02/src/02_cls_example.cc"

---

## 접근자 (Accessor)와 변경자 (Mutator)

> Accessors and mutators (get and set functions) may be named **like variables**.

### 접근자 멤버 함수 (Accessor, Getter)

- 호스트 객체(host object)의 데이터 멤버 값을 읽어오는 멤버 함수
- `const` 한정자를 사용한 멤버 함수의 데이터 멤버 변경 방지 명시
  - `const` 한정자를 사용하는 멤버 함수 내에서 데이터 멤버 수정 시 컴파일 오류 발생

[//]: # "INCLUDE: ./cpp/02/src/02_cls_example.cc --from 12 --to 12 --no-comment"

### 변경자 멤버 함수 (Mutator, Setter)

- 호스트 객체의 데이터 멤버 값을 수정하는 멤버 함수
  - 데이터 멤버 외에 다른 부수 효과(side effects) 발생 금지

[//]: # "INCLUDE: ./cpp/02/src/02_cls_example.cc --from 15 --to 15 --no-comment"

---

## 인라인 (`inline`)

- `inline` 함수는 동일한 정의를 여러 번역 단위에 둘 수 있음(예: 헤더에 함수 정의)
- `inline` 지정은 함수 호출을 본문 코드로 대체하는 **인라인 최적화를 보장하지 않음**

[//]: # "INCLUDE: ./cpp/02/src/03_inline1.cc"
[//]: # "INCLUDE: ./cpp/02/src/04_inline2.cc"

- `inline` 지정 여부와 실제 인라인 최적화 여부는 일치하지 않을 수 있음
- 컴파일러는 코드 복잡도와 최적화 설정 등을 고려해 인라인 최적화 결정

---

## 인라인과 ODR (One Definition Rule)

- ODR(단일 정의 규칙): 외부 연결의 일반 함수는 프로그램 전체에 정의 하나만 허용

| 헤더의 함수 정의 | `inline` 없음 | `inline` 있음 |
| ---------------- | ------------- | ------------- |
| 두 소스 파일에서 포함 | 각 번역 단위에 정의 생성 | 각 번역 단위에 정의 생성 |
| ODR·링크 결과 | 중복 정의로 ODR 위반; 보통 링크 오류 | ODR 조건을 만족하는 동일 정의 허용 |

### 헤더 예시: 두 소스 파일에서 함께 포함

[//]: # "INCLUDE: ./cpp/02/src/05_inline_odr.hpp"

- `first.cc`: 헤더 포함 후 `Square(3)` 호출; `second.cc`: 같은 헤더 포함 후 `Square(4)` 호출
- **호출을 본문으로 펼치지 않아도** 여러 정의 허용; 프로그램에서는 하나의 함수로 취급
- 동일 토큰·이름 조회 등 ODR 조건 준수 필요; 헤더 가드는 **번역 단위 내부**의 중복 포함만 방지

---

## 암묵적 (Implicit) 인라인 함수

- 클래스 내부에 정의된 모든 멤버 함수: **암묵적인** 인라인 함수

[//]: # "INCLUDE: ./cpp/02/src/00_cls_circle_impl.cc --from 2 --to 9 --no-comment"

- 클래스 정의 안에서 정의한 함수는 암묵적으로 인라인 함수가 됨

[//]: # "INCLUDE: ./cpp/02/src/00_cls_circle_impl.cc --from 19 --to 20 --no-comment"

---

## 구조체 vs 클래스

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 2 --to 9 --no-comment"

- 위 코드를 구조체로 변경하면 아래와 같음

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 13 --to 20 --no-comment"

---

## 구조체 vs 클래스 (Cont'd)

> Use a struct only for passive objects that carry data; everything else is a class.

- 클래스 내 기본 접근 지정자: `private`, 구조체 내 기본 접근 지정자: `public`
- **행위 없이**(passive) 데이터만을 표현하는 사용자 정의 타입 생성 시 구조체 사용
- 행위가 포함되면서 데이터를 같이 표현하는 사용자 정의 타입 생성 시 클래스 사용
  - **C++ 구조체: 멤버 함수를 선언 및 정의해 사용할 수 있으나, 사용을 권장하지 않음**

---

## 함수 오버로딩 (Function Overloading)

- 함수의 이름이 같더라도 **함수 매개변수의 형태가 다르면** 서로 다른 함수로 간주해 이름이 같은 함수 여러 개 사용 가능

[//]: # "INCLUDE: ./cpp/02/src/05_overloading.cc"

---

## 함수 오버로딩 (Function Overloading) (Cont'd - 1)

- **매개변수 목록이 같고 반환 타입만 다르면** 오버로딩 불가(컴파일 오류)

```cpp
int GetRadius() { return 10; }
double GetRadius() { return 20.0; }
```

### 함수 오버로딩 해석 (Function Overload Resolution)

- 전달인자의 형태와 함수 매개변수의 형태가 서로 일치하지 않으면, 아래 순서에 따른 매개변수 형태 변환 시도하여 가장 적합한 함수를 찾아 호출
  - **변환 과정을 통해 후보 함수가 2개 이상 발견될 경우 모호성 문제가 발생하여 컴파일 오류 발생**

#### Ranking of Implicit Conversion Sequences

1. Exact match: no conversion required
2. Promotion: integer promotion (e.g., `bool`, `char`, `short` → `int`),
   floating-point promotion (e.g., `float` → `double`)
3. Conversion: integral conversion, floating-point conversion, floating-integral conversion, ...

---

## 함수 오버로딩 (Function Overloading) (Cont'd - 2)

- 함수 오버로딩을 올바르게 사용한 경우

[//]: # "INCLUDE: ./cpp/02/src/06_overloading_example.cc"

---

## 함수 오버로딩 (Function Overloading) (Cont'd - 3)

- 함수 오버로딩 해석 중 모호성 문제가 발생하는 경우

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 24 --to 37 --no-comment"

- GCC 13.3 컴파일 결과

```text
error: call of overloaded 'Print(long int)' is ambiguous
note: candidate: 'void Print(int)'
note: candidate: 'void Print(double)'
```

---

## 생성자 (Constructor)와 소멸자 (Destructor)

![center](img/04-Figure_7_6.png)

- 생성자: 객체 생성 시 자동 호출되는 특별한 멤버 함수
- 소멸자: 객체 소멸 시 자동 호출되는 특별한 멤버 함수

---

## 생성자

> A constructor is a member function that creates an object when it is called and can initialize the data members of an object when it is executed.

- 생성자는 반환 타입을 선언하지 않음
- 함수 이름: 클래스 이름과 같음
- 객체를 초기화하는 함수이므로 `const` 한정자 사용 불가

### 생성자 종류

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 41 --to 46 --no-comment"

- 생성자는 매개변수 목록을 다르게 하여 오버로딩 가능

---

## 생성자 (Cont'd - 1)

### 초기화 목록 (Initialization List)

- 생성자 호출 시 데이터 멤버의 초기화 값 지정 가능

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 50 --to 58 --no-comment"

- 초기화 목록에 선언된 데이터 멤버: 초기화 값으로 직접 초기화됨
  - `radius_(radius)` 부분: `double radius_ = radius`로 평가됨
- 초기화 목록에서 생략한 데이터 멤버는 기본 초기화됨
  - 기본 타입 멤버의 값은 불확정이며, 클래스 타입 멤버는 기본 생성자로 초기화됨
- `const` 데이터 멤버는 초기화 목록 또는 기본 멤버 초기화자로 초기화

---

## 생성자 (Cont'd - 2)

### 초기화 목록 vs 생성자 본문의 성능 차이

[//]: # "INCLUDE: ./cpp/02/src/07_cmp_ctor_performance.cc --from 17 --to 32 --no-comment"

- 클래스 타입 데이터 멤버의 경우 **성능 차이**가 명확함

---

## 소멸자

> A destructor is guaranteed to be automatically called and executed by the system when the object instantiated from the class goes out of scope.

- 소멸자는 반환 타입을 선언하지 않음
- 함수 이름: 클래스 이름과 같으나, 함수 이름 앞에 `~` 기호 사용
- 객체의 소멸을 처리하는 함수이므로 `const` 한정자 사용 불가

### 소멸자 종류

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 62 --to 69 --no-comment"

- 생성자와 다르게 소멸자는 유일하며, 오버로딩 불가

---

## 클래스 필수 멤버 함수

![h:250 center](img/05-Figure_7_8.png)

- 생성자를 선언하지 않으면 컴파일러가 기본 생성자를 암묵적으로 선언
- 복사 생성자를 선언하지 않으면 컴파일러가 조건에 따라 복사 생성자를 암묵적으로 선언
- 소멸자를 선언하지 않으면 컴파일러가 소멸자를 암묵적으로 선언

---

## 클래스 필수 멤버 함수 (Cont'd - 1)

### 생성자와 소멸자를 사용하는 인스턴스

[//]: # "INCLUDE: ./cpp/02/src/08_cls_necessary_methods.cc --to 20"

---

## 클래스 필수 멤버 함수 (Cont'd - 2)

[//]: # "INCLUDE: ./cpp/02/src/08_cls_necessary_methods.cc --from 22"

---

## 클래스 필수 멤버 함수 (Cont'd - 3)

### 인스턴스 동적 할당

[//]: # "INCLUDE: ./cpp/02/src/09_cls_necessary_methods_dynamic.cc --to 20"

---

## 클래스 필수 멤버 함수 (Cont'd - 4)

[//]: # "INCLUDE: ./cpp/02/src/09_cls_necessary_methods_dynamic.cc --from 22"

- **C 스타일**: 동적 할당 시 생성자가 호출되지 않고, 동적 해제 시 소멸자가 호출되지 않음
- **C++ 스타일**: 동적 할당 시 생성자가 호출되며, 동적 해제 시 소멸자가 호출됨

---

## 인스턴스 데이터 멤버 (Instance Data Members)

- 객체의 속성을 표현

![center](img/06-Figure_7_9.png)

- 객체들 간 데이터 멤버: 독립적임
  - 서로 다른 메모리 영역에 할당
- 클래스 불변 조건을 보호해야 하는 데이터 멤버는 캡슐화(encapsulation)
  - 캡슐화: 데이터 멤버를 `private`으로 숨기고 멤버 함수를 통해서만 접근하게 하는 OOP 원칙
  - 단순 데이터 집합은 `struct`의 `public` 멤버로 표현 가능

---

## 인스턴스 멤버 함수 (Instance Member Functions)

- 객체의 행위를 표현

![center](img/07-Figure_7_10.png)

- 멤버 함수의 코드는 객체마다 복제되지 않고 코드 영역(code segment)에 하나만 존재
- 여러 접근 지정자를 사용할 수 있음
  - 객체: 오직 `public` 멤버 함수를 통해서만 데이터 멤버를 조회 및 조작해야 함
  - 정의된 멤버 함수만을 사용하여 `private` 데이터 멤버로의 잘못된 접근 및 연산 억제 목적

---

## 인스턴스 멤버 함수 선택자

![center](img/08-Figure_7_11.png)

- 객체로부터 멤버 함수를 선택할 경우 `.` 연산자 사용
- 객체를 가리키는 포인터로부터 멤버 함수를 선택할 경우 `->` 연산자 사용
- 두 연산자의 결합 방향: 왼쪽에서 오른쪽(→)

---

## `this` 포인터

- 모든 비정적 멤버 함수에서 `this` 포인터를 암묵적으로 사용할 수 있음
- `this` 포인터는 멤버 함수를 호출한 객체(호스트 객체)의 주소를 가리킴
- 멤버 함수 내부에서는 `this`를 통해 해당 객체의 멤버 변수와 멤버 함수에 접근 가능

[//]: # "INCLUDE: ./cpp/02/src/02_cls_example.cc --from 12 --to 12 --no-comment"
[//]: # "INCLUDE: ./cpp/02/src/02_cls_example.cc --from 20 --to 21 --no-comment"

- 비정적 멤버 함수는 개념적으로 `this` 포인터를 통해 호출 객체에 접근

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 73 --to 73 --no-comment"
[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 78 --to 80 --no-comment"

---

## 분할 컴파일 (Separate Compilation)

- 클래스 정의: 헤더 파일(선언부, interface)에 작성
  - 클래스 멤버 함수: 선언 형태
  - 간단한 수준의 멤버 함수: 선언이 아닌 정의를 하기도 함(e.g., 변경자, 접근자)
- 클래스 멤버 함수의 정의: 소스코드 파일(구현부, implementation)에 작성

![center](img/09-Figure_7_14.png)

---

## 분할 컴파일 과정

![center](img/10-Figure_7_15.png)

---

## 분할 컴파일 과정 (Cont'd)

```text
.
├── main.cc
├── rectangle.cc
└── rectangle.hpp
```

```shell
g++ -c rectangle.cc                   # get a rectangle.o
g++ -c main.cc                        # get a main.o
g++ -o application rectangle.o main.o # get an application
```

```shell
# The above processes can be simply used with one command as shown below.
g++ -o application rectangle.cc main.cc
```

```shell
# If there are too many files to list in the compiler:
g++ -o application *.cc
```

---

## 분할 컴파일 활용 예: SDK 배포

- SDK 배포 시, **인터페이스는 헤더 파일**에, **구현은 라이브러리** 파일로 제공
  - 라이브러리: 여러 개의 목적 파일(`.o`)을 묶은 파일(`.a`, `.so` 등)

### 예시 시나리오

- 회사 A: 독자적 알고리즘을 가진 `Foo` 클래스를 개발
- 회사 B: `Foo` 클래스를 사용해야 하지만, 구현 세부사항은 알 필요 없음

### 보안 및 배포 방식

- 클래스 선언은 **헤더 파일에**, 멤버 함수 구현은 **소스 파일에** 작성
- 소스 파일을 컴파일하여 **라이브러리 파일**로 변환 후 제공
- 라이브러리는 소스 코드를 공개하지 않으므로 구현 세부사항을 보호할 수 있음
  - 단, **완벽한 보호는 아님**: 기계어와 심볼 분석(리버스 엔지니어링)은 가능
  - 원본 소스(변수명, 주석, 구조)는 복원되지 않지만, 동작 원리는 시간과 노력을 들이면 추정 가능
  - 즉, 라이브러리 배포는 **분석 난도를 높여 유출 위험을 줄이는 방식**
- 회사 B는 헤더와 라이브러리만으로 `Foo` 클래스를 사용할 수 있음

---

## 헤더 가드

- 헤더 파일이 여러 번 포함되는 것을 방지하기 위해 사용하는 전처리기 지시문

### 매크로 헤더 가드 (`#ifndef`)

[//]: # "INCLUDE: ./cpp/02/src/cstyle.h"

### `#pragma once`

[//]: # "INCLUDE: ./cpp/02/src/cppstyle.hpp"

- `#pragma once`는 비표준 확장이므로 일부 컴파일러에서 지원되지 않을 수 있음
- 주요 C++ 컴파일러에서 지원하지만 이식성이 필요하면 매크로 헤더 가드 사용

---

## 분할 컴파일 실습

[//]: # "INCLUDE: ./cpp/02/src/rectangle/Makefile --reference"

- `rectangle.hpp`

[//]: # "INCLUDE: ./cpp/02/src/rectangle/rectangle.hpp"

- `default`: 컴파일러가 자동 생성하는 기본 구현을 **명시적으로** 사용(특수 멤버 함수에만 적용 가능)
- `delete`: 특정 함수의 사용 금지(모든 함수 적용 가능)

---

## 분할 컴파일 실습 (Cont'd - 1)

- `rectangle.cc`

[//]: # "INCLUDE: ./cpp/02/src/rectangle/rectangle.cc"

---

## 분할 컴파일 실습 (Cont'd - 2)

- `main.cc`

[//]: # "INCLUDE: ./cpp/02/src/rectangle/main.cc"

---

## 정적 멤버 (Static Members)

![center](img/11-Figure_7_13.png)

- 인스턴스 데이터 멤버: 각 객체에 포함됨
- 정적 데이터 멤버: 클래스의 모든 객체가 하나의 객체를 공유
- 멤버 함수: 인스턴스별로 복제되지 않음
- 클래스는 인스턴스 멤버와 정적 멤버를 가질 수 있음

---

## 정적 데이터 멤버 (Static Data Members)

- **모든 인스턴스가 공유하는 데이터 멤버**
- 정적 저장 기간을 가지며 클래스 타입이면 생성자를 통해 초기화 가능
- 클래스 정의 안에서 `static` 키워드로 선언
- C++14에서는 클래스 정의 밖(네임스페이스 범위)에 정의를 한 번 작성해야 함

[//]: # "INCLUDE: ./cpp/02/src/_snippet.cc --from 85 --to 92 --no-comment"

---

## 정적 멤버 함수 (Static Member Functions)

- `static` 키워드를 사용한 클래스 내부에 선언 혹은 정의
  - 선언 시 멤버 함수와 마찬가지로 클래스 외부에서 범위 지정 연산자를 사용하여 정의

[//]: # "INCLUDE: ./cpp/02/src/10_static.cc --from 2 --to 8 --no-comment"

---

## 정적 멤버 함수 호출

- 정적 멤버 함수: 두 가지 형태로 호출 가능

[//]: # "INCLUDE: ./cpp/02/src/10_static.cc --from 15 --to 15 --no-comment"
[//]: # "INCLUDE: ./cpp/02/src/10_static.cc --from 23 --to 24 --no-comment"

### 정적 멤버 함수 사용 시 주의사항

- 정적 멤버 함수: **`this` 포인터가 없음**
  - 정적 멤버 함수: 인스턴스 데이터 멤버 접근 불가
  - 인스턴스 멤버 함수: 정적 데이터 멤버로 접근 가능
    - 정적 데이터 멤버: 프로그램 실행 시 메모리에 할당됨
    - **인스턴스를 사용할 시점에서의 정적 데이터 멤버: 항상 준비되어 있음**
- 인스턴스 데이터 멤버 접근 시 인스턴스 멤버 함수 사용 권장
- 정적 데이터 멤버 접근 시 정적 멤버 함수 사용 권장

---

## 정적 멤버가 추가된 클래스 예제

[//]: # "INCLUDE: ./cpp/02/src/rectangle_static/Makefile --reference"

- `rectangle.hpp`

[//]: # "INCLUDE: ./cpp/02/src/rectangle_static/rectangle.hpp"

---

## 정적 멤버가 추가된 클래스 예제 (Cont'd - 1)

- `rectangle.cc`

[//]: # "INCLUDE: ./cpp/02/src/rectangle_static/rectangle.cc --to 19"

---

## 정적 멤버가 추가된 클래스 예제 (Cont'd - 2)

[//]: # "INCLUDE: ./cpp/02/src/rectangle_static/rectangle.cc --from 21"

---

## 정적 멤버가 추가된 클래스 예제 (Cont'd - 3)

- `main.cc`

[//]: # "INCLUDE: ./cpp/02/src/rectangle_static/main.cc"

---

## 참고 자료 (References)

- C++ Programming: An Object-Oriented Approach (Forouzan & Gilberg, 2019) §7 — "Objects and Classes"
- C++14 (ISO/IEC 14882:2014) §3.2 — "One definition rule"
- C++14 (ISO/IEC 14882:2014) §7.1.2 — "Function specifiers"
- C++14 (ISO/IEC 14882:2014) §9.4.2 — "Static data members"
- C++14 (ISO/IEC 14882:2014) §13.3 — "Overload resolution"
- **Google C++ Style Guide — Function Names**: [https://google.github.io/styleguide/cppguide.html#Function_Names](https://google.github.io/styleguide/cppguide.html#Function_Names)
- **Google C++ Style Guide — Structs vs. Classes**: [https://google.github.io/styleguide/cppguide.html#Structs_vs._Classes](https://google.github.io/styleguide/cppguide.html#Structs_vs._Classes)
- **inline specifier (cppreference)**: [https://en.cppreference.com/w/cpp/language/inline](https://en.cppreference.com/w/cpp/language/inline)
- **Overload resolution (cppreference)**: [https://en.cppreference.com/w/cpp/language/overload_resolution](https://en.cppreference.com/w/cpp/language/overload_resolution)
