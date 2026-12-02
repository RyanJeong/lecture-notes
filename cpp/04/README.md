<!-- _class: lead -->

# 객체지향프로그래밍

## 문자열

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## C 문자열 (C-Strings)

- `char` 타입 배열을 사용해 문자열 기록
  - `char` 타입 배열 마지막 요소에는 문자열 끝을 표현하는 널 문자(null character, `\0`) 저장

![center](img/00-Figure_10_1.png)

- 문자열 선언 시 축약 표현(shorthand) 사용 가능

![center](img/01-Figure_10_2.png)

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 3 --to 3 --no-comment"

---

## C 문자열 (C-Strings) (Cont'd - 1)

### 문자열 리터럴

- **읽기 전용 영역(.rodata)에 할당되는 이름 없는 상수 객체**
  - 문자열 리터럴 등 상수 데이터가 저장됨
  - 힙 영역처럼 이름 없는 객체 허용
- 포인터를 통해 문자열 리터럴에 접근 가능
  - C++에서는 `const char*`로만 가리킬 수 있음(`char*` 변환은 C++11부터 금지)

![center](img/02-Figure_10_5.png)

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 11 --to 12 --no-comment"

---

## C 문자열 (C-Strings) (Cont'd - 2)

### C 문자열 한계 1 - 메모리 관리

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 18 --to 23 --no-comment"

---

## C 문자열 (C-Strings) (Cont'd - 3)

### C 문자열 한계 2 - 문자열 길이 계산

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 28 --to 39 --no-comment"
[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 46 --to 47 --no-comment"

---

## C 문자열 (C-Strings) (Cont'd - 4)

### C 문자열 한계 3 - 문자열 조작

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 56 --to 60 --no-comment"
[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 68 --to 80 --no-comment"

---

## C++ 문자열

- C++는 표준 문자열 제공, `<string>` 헤더 파일 포함 시 사용 가능
- **클래스**로 구현되어 있음
- 논리적 문자열 크기는 끝의 널 문자를 포함하지 않음
- 문자열 크기(size)와 용량(capacity) 개념 사용
- 문자열 저장 방식은 구현에 따라 다르며 짧은 문자열은 객체 내부에 저장될 수 있음

![center](img/03-Figure_10_7.png)

---

## C++ 문자열 (Cont'd - 1)

### C++ 문자열 데이터 멤버

- 포인터
  - 힙 영역에 기록되어 있는 문자열을 가리킴(짧은 문자열은 객체 내부 버퍼를 사용하는 구현도 있음)
- 크기(size)
  - 문자열 객체의 문자열 길이(현재 저장된 문자 수)
- 용량(capacity)
  - 문자열 객체가 **현재 사용 중인 메모리 재할당 없이 저장할 수 있는** 최대 문자 수

#### 크기와 용량을 구분한 이유

- 문자열 인스턴스의 **잦은 힙 메모리 영역 재할당을 최대한 억제하여 성능을 개선하기 위함**
- 크기가 $s$이고 용량이 $c$인 문자열에 길이가 $l$인 문자열을 연결하는 경우
  - $c \geq s + l$이면 재할당 없이 연결 가능
  - $c < s + l$이면 재할당될 수 있으며 새 용량의 증가 정책은 구현에 따라 다름

---

## C++ 문자열 (Cont'd - 2)

### C++ 문자열 인스턴스의 상황별 용량 관리

- 문자열 객체의 크기가 3, 용량이 6인 경우

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 92 --to 93 --no-comment"

- 해당 문자열 객체에 길이가 2인 문자열을 연결하는 경우:
  - 힙 영역 재할당 없이 문자열 연결

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 97 --to 98 --no-comment"

- 해당 문자열 객체에 길이가 2인 문자열을 다시 한 번 연결하는 경우:
  - 힙 영역 재할당 후 문자열 연결

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 102 --to 103 --no-comment"

---

## C++ 문자열 (Cont'd - 3)

### 간단한 C++ 문자열 클래스 구현

[//]: # "INCLUDE: ./cpp/04/src/mystring1/Makefile --reference"

- `mystring.hpp`

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.hpp --to 15"

---

## C++ 문자열 (Cont'd - 4)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.hpp --from 17"

---

## C++ 문자열 (Cont'd - 5)

- `mystring.cc`

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.cc --to 14"

---

## C++ 문자열 (Cont'd - 6)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.cc --from 16 --to 36"

---

## C++ 문자열 (Cont'd - 7)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.cc --from 38 --to 59"

---

## C++ 문자열 (Cont'd - 8)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.cc --from 61 --to 81"

---

## C++ 문자열 (Cont'd - 9)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/mystring.cc --from 83"

---

## C++ 문자열 (Cont'd - 10)

- `main.cc`

[//]: # "INCLUDE: ./cpp/04/src/mystring1/main.cc --to 15"

---

## C++ 문자열 (Cont'd - 11)

[//]: # "INCLUDE: ./cpp/04/src/mystring1/main.cc --from 17"

---

## 얕은 복사 (Shallow Copy) vs 깊은 복사 (Deep Copy)

### 얕은 복사

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 111 --to 125 --no-comment"

- 컴파일러가 암묵적으로 정의한 복사 생성자는 멤버별 복사(memberwise copy) 수행
  - 포인터 멤버는 주소 값만 복사되므로 두 객체가 같은 힙 메모리를 가리킴(얕은 복사, shallow copy)

---

## 얕은 복사 (Shallow Copy) vs 깊은 복사 (Deep Copy) (Cont'd - 1)

### 얕은 복사의 한계

- 얕은 복사는 포인터 자체만 복사하기 때문에 동적 할당된 메모리에 대한 여러 문제를 발생시킴
  - **이중 해제(double free)**: 소멸자에서 같은 메모리를 여러 번 해제하려고 시도
  - **메모리 누수(memory leak)**: 얕은 복사 대입 시 대입받는 객체가 원래 가리키던 메모리를 해제할 수 없게 됨
  - **의도치 않은 데이터 변경**: 한 객체의 변경이 다른 객체에도 영향을 줌

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 130 --to 135 --no-comment"

```shell
free(): double free detected in tcache 2
Aborted
```

---

## 얕은 복사 (Shallow Copy) vs 깊은 복사 (Deep Copy) (Cont'd - 2)

### 깊은 복사

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 143 --to 160 --no-comment"

---

## 얕은 복사 (Shallow Copy) vs 깊은 복사 (Deep Copy) (Cont'd - 3)

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 165 --to 171 --no-comment"

- 인스턴스 복사 시 동적 할당된 데이터 멤버를 갖는 인스턴스는 **명시적으로 깊은 복사를 해야 함**
- 깊은 복사가 필요한 경우:
  - 클래스가 동적으로 할당된 메모리를 가리키는 포인터를 포함할 때
  - 복사 후 각 객체가 독립적으로 데이터를 수정할 수 있어야 할 때
  - 소멸자가 동적 할당된 메모리를 해제하는 작업을 수행할 때
- 같은 이유로 복사 대입 연산자도 깊은 복사로 구현해야 함(연산자 오버로딩 챕터에서 다룸)

---

## 참조 반환 멤버 함수

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 180 --to 196 --no-comment"

- 참조 반환의 이점:
  1. 반환 객체 복사 방지
  2. 멤버 함수 호출 연쇄 지원

---

## `explicit`

- 암묵적 변환(implicit conversion)을 불허하고자 할 때 사용

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 200 --to 214 --no-comment"

- **모호한 표현을 사용하지 못하도록 강제함**으로써 코드 가독성을 높일 수 있음
- `MyString` 클래스의 `explicit` 키워드를 제거하면 `MyString str = 10` 표현이 가능해짐
  - **문자열 객체에 10을 대입하는 표현은 모호하고 불명확함**
    > 문자열 객체에 10이라는 수를 문자열로 저장하라는 것인가?
    > 문자열 객체의 용량을 10으로 설정하는 것인가?

---

## 표준 C++ 문자열

- 크기와 용량 관련 멤버 함수

[//]: # "INCLUDE: ./cpp/04/src/00_str1.cc"

---

## 표준 C++ 문자열 (Cont'd - 1)

- 입출력 연산자(`>>`, `<<`) 사용

[//]: # "INCLUDE: ./cpp/04/src/01_str2.cc"

---

## 표준 C++ 문자열 (Cont'd - 2)

- `std::getline`을 사용한 한 줄 입력

[//]: # "INCLUDE: ./cpp/04/src/02_str3.cc"

---

## 표준 C++ 문자열 (Cont'd - 3)

- 문자 조회와 변경

[//]: # "INCLUDE: ./cpp/04/src/03_str4.cc"

---

## 표준 C++ 문자열 (Cont'd - 4)

- 부분 문자열 추출(`substr`)

[//]: # "INCLUDE: ./cpp/04/src/04_str5.cc"

---

## 표준 C++ 문자열 (Cont'd - 5)

### 문자열 검색 관련 함수와 `std::string::npos`

- 문자열 검색 함수(`find`, `rfind`, `find_first_of` 등)의 반환값
  - 검색 성공 시: 찾은 위치의 인덱스(0-based) 반환
  - 검색 실패 시: `std::string::npos` 값 반환
- `std::string::npos`
  - 문자열 내에서 위치를 찾지 못했음을 나타내는 상수
  - `std::string::size_type` 타입의 최대값
  - 검색 결과를 `std::string::npos`와 비교해 실패 여부 확인

[//]: # "INCLUDE: ./cpp/04/src/_snippet.cc --from 219 --to 224 --no-comment"

---

## 표준 C++ 문자열 (Cont'd - 6)

### 정방향·역방향 문자 검색

![center](img/04-Figure_10_8.png)

---

## 표준 C++ 문자열 (Cont'd - 7)

- 정방향 검색(`find`)

[//]: # "INCLUDE: ./cpp/04/src/05_str_find.cc"

---

## 표준 C++ 문자열 (Cont'd - 8)

- 역방향 검색(`rfind`)

[//]: # "INCLUDE: ./cpp/04/src/06_str_rfind.cc"

---

## 표준 C++ 문자열 (Cont'd - 9)

### 문자 집합 (Character Set)에 속한 문자 검색

![center](img/05-Figure_10_9.png)

---

## 표준 C++ 문자열 (Cont'd - 10)

- 정방향 포함 문자 검색(`find_first_of`), 역방향 포함 문자 검색(`find_last_of`)

[//]: # "INCLUDE: ./cpp/04/src/07_str_find_of.cc"

---

## 표준 C++ 문자열 (Cont'd - 11)

- 정방향 불포함 문자 검색(`find_first_not_of`), 역방향 불포함 문자 검색(`find_last_not_of`)

[//]: # "INCLUDE: ./cpp/04/src/08_str_find_not_of.cc"

---

## 표준 C++ 문자열 (Cont'd - 12)

- `find`와 `rfind`로 부분 문자열 포함 여부 확인

[//]: # "INCLUDE: ./cpp/04/src/09_str_find_example.cc"

---

## 표준 C++ 문자열 (Cont'd - 13)

### 토큰화 (Tokenizing)

- 텍스트를 의미 있는 단위(토큰)로 분리하는 과정
  - 활용 예: 구분자(delimiter)로 분리된 단어 추출, CSV 필드 분리, 명령행 전달인자 파싱
- C++ 문자열에서의 토큰화 구현 방법
  1. `find_first_not_of`: 구분자가 아닌 첫 문자 위치를 찾음(토큰 시작점)
  2. `find_first_of`: 구분자의 위치를 찾음(토큰 종료점)
  3. `substr`: 시작점과 종료점 사이의 부분 문자열(토큰)을 추출

![center](img/06-Figure_10_10.png)

---

## 표준 C++ 문자열 (Cont'd - 14)

- 한 줄의 텍스트에서 단어 추출

[//]: # "INCLUDE: ./cpp/04/src/10_token.cc"

---

## 표준 C++ 문자열 (Cont'd - 15)

### 두 문자열 비교

![center](img/07-Figure_10_11.png)

---

## 표준 C++ 문자열 (Cont'd - 16)

- 정수 결과를 반환하는 문자열 비교(`compare`)

[//]: # "INCLUDE: ./cpp/04/src/11_str_cmp1.cc"

---

## 표준 C++ 문자열 (Cont'd - 17)

- 관계 연산자를 사용한 문자열 비교

[//]: # "INCLUDE: ./cpp/04/src/12_str_cmp2.cc"

---

## 표준 C++ 문자열 (Cont'd - 18)

### 문자열 수정 멤버 함수 - `append`, `insert`, `replace`, `assign`

![center](img/08-Figure_10_12.png)

---

## 표준 C++ 문자열 (Cont'd - 19)

- C++ 문자열 수정 - 1

[//]: # "INCLUDE: ./cpp/04/src/13_str_mod1.cc"

---

## 표준 C++ 문자열 (Cont'd - 20)

- C++ 문자열 수정 - 2

[//]: # "INCLUDE: ./cpp/04/src/14_str_mod2.cc"

---

## 표준 C++ 문자열 (Cont'd - 21)

- C++ 문자열 수정 - 3

[//]: # "INCLUDE: ./cpp/04/src/15_str_mod3.cc"

---

## 표준 C++ 문자열 (Cont'd - 22)

- C++ 문자열 수정 - 4

[//]: # "INCLUDE: ./cpp/04/src/16_str_mod4.cc"

---

## 표준 C++ 문자열 (Cont'd - 23)

- C++ 문자열을 문자 배열과 C 문자열로 변환

[//]: # "INCLUDE: ./cpp/04/src/17_str_mod5.cc"

- `c_str()`은 널 문자로 끝나는 연속 문자 배열을 가리키는 포인터 반환
- 끝의 널 문자는 `size()`가 반환하는 문자열 길이에 포함되지 않음

---

## 참고 자료 (References)

- C++ Programming: An Object-Oriented Approach (Forouzan & Gilberg, 2019) §10 — "Strings"
- C++14 (ISO/IEC 14882:2014) §12.8 — "Copying and moving class objects"
- C++14 (ISO/IEC 14882:2014) §21.4 — "Class template basic_string"
- **std::string (cplusplus.com)**: [https://cplusplus.com/reference/string/string/](https://cplusplus.com/reference/string/string/)
- **std::basic_string (cppreference)**: [https://en.cppreference.com/w/cpp/string/basic_string](https://en.cppreference.com/w/cpp/string/basic_string)
