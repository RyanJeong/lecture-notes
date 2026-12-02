<!-- _class: lead -->

# 객체지향프로그래밍

## 오리엔테이션

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 절차적 프로그래밍 vs 객체지향 프로그래밍

### Procedural Programming

- 함수(functions) 중심이며, 데이터(수동적 객체, passive objects)와 함수가 **분리**된 채 절차에 따라 프로그램 동작

[//]: # "INCLUDE: ./cpp/00/src/procedural_vs_oop.cc --from 2 --to 6 --no-comment"

### Object-Oriented Programming

- 객체(objects) 중심이며, 데이터(능동적 객체, active objects)와 함수가 **결합**된 객체들의 상호작용으로 프로그램 동작

[//]: # "INCLUDE: ./cpp/00/src/procedural_vs_oop.cc --from 10 --to 15 --no-comment"

---

## 절차적 프로그래밍 vs 객체지향 프로그래밍 (Cont'd)

![center h:420](img/00-oop-vs-pp.png)

- C는 절차적 프로그래밍 언어
- C++는 절차적·객체지향 프로그래밍을 모두 지원하는 다중 패러다임 언어

---

## 교과목 목표

### C++를 통한 객체지향 프로그래밍 패러다임 이해

> Object-oriented programming (**OOP**) is a programming paradigm that organizes software design around **objects that combine state and behavior**, and employs techniques such as **data abstraction**, **encapsulation**, **messaging**, **modularity**, **polymorphism**, and **inheritance**.

- Bjarne Stroustrup의 "C with Classes"(1979)에서 출발
  - C에 클래스를 추가한 언어이며, 1983년 C++로 이름 변경

| ![h:250 center](img/01-oop.png) | ![h:250 center](img/02-oop.png) |
| ------------------------------- | ------------------------------- |

---

## C++의 강점

### C 문법과의 유사성을 바탕으로 객체지향 개념 학습

![center](img/03-books.png)

---

## C++의 강점 (Cont'd - 1)

### 고성능 및 고효율

![center h:450](img/04-benchmarks.png)

---

## C++의 강점 (Cont'd - 2)

### 다중 패러다임 언어

- 절차적 프로그래밍, 객체지향 프로그래밍, 제네릭 프로그래밍(generic programming) 지원
- **높은 범용성**: PYPL 프로그래밍 언어 인기 지수 상위권

![center h:400](img/05-ranking.png)

---

## C++의 강점 (Cont'd - 3)

### 광범위한 활용 분야

![center](img/06-usages.png)

---

## 교재

| ![center h:200](img/07-textbook.png) | ![center h:200](img/08-textbook.png) | ![center h:200](img/09-textbook.png) |
| ------------------------------------ | ------------------------------------ | ------------------------------------ |

### Main Textbook

- Forouzan, B. A., & Gilberg, R. F. (2021). 포르잔 C++ 바이블(윤인성, Trans.). 한빛아카데미
  - 원저: C++ Programming: An Object-Oriented Approach

### Supplementary Textbook

- Forouzan, B. A., & Gilberg, R. F. (2019). C++ programming: An object-oriented approach. McGraw-Hill Education.
- Stroustrup, B. (2013). The C++ programming language (4th ed.). Addison-Wesley.

---

## 실습 환경

- Visual Studio Code + Docker
  - 일관된 개발 환경 제공
  - 구축 방법은 참고 자료의 실습 환경 안내 문서 참조
- **본 수업은 C++14 (ISO/IEC 14882:2014)를 사용**
  - C++11의 `auto`, 람다, 이동 의미론, 스마트 포인터 포함
  - C++14에서 추가된 일반화 람다, `std::make_unique` 사용 가능
  - C++17 이후 기능(`std::optional`, 구조적 바인딩 등)은 사용하지 않음

---

## 평가

|   구분   | 배점 |            비고            |
| :------: | :--: | :------------------------: |
| 중간고사 | 30%  |  필기시험(주관식/객관식)   |
| 기말고사 | 30%  |  필기시험(주관식/객관식)   |
|   과제   | 30%  | 보고서 1회, 프로그래밍 2회 |
|   출석   | 10%  |   4분의 1 이상 결석 시 F   |
|   합계   | 100% |                            |

> 공식 증빙 자료 제출 시 지각 또는 결석 출결 정정 가능

---

## 참고 자료 (References)

- **Bjarne Stroustrup's Homepage**: [https://www.stroustrup.com/](https://www.stroustrup.com/)
- **C versus C++ (UAF CS 301)**: [https://www.cs.uaf.edu/courses/cs301/2014-fall/notes/c-versus-cpp/index.html](https://www.cs.uaf.edu/courses/cs301/2014-fall/notes/c-versus-cpp/index.html)
- **Energy Efficiency across Programming Languages (SLE 2017)**: [https://greenlab.di.uminho.pt/wp-content/uploads/2017/09/paperSLE.pdf](https://greenlab.di.uminho.pt/wp-content/uploads/2017/09/paperSLE.pdf)
- **PYPL PopularitY of Programming Language**: [https://pypl.github.io/PYPL.html](https://pypl.github.io/PYPL.html)
- **C++ Applications**: [https://www.stroustrup.com/applications.html](https://www.stroustrup.com/applications.html)
- **포르잔 C++ 바이블 (한빛아카데미)**: [https://www.hanbit.co.kr/store/books/look.php?p_code=B1851418066](https://www.hanbit.co.kr/store/books/look.php?p_code=B1851418066)
- **C++ Programming: An Object-Oriented Approach (McGraw-Hill)**: [https://www.amazon.com/Programming-Object-Oriented-Approach-Behrouz-Forouzan-ebook/dp/B07MVJTL2T](https://www.amazon.com/Programming-Object-Oriented-Approach-Behrouz-Forouzan-ebook/dp/B07MVJTL2T)
- **The C++ Programming Language, 4th ed.**: [https://www.stroustrup.com/4th.html](https://www.stroustrup.com/4th.html)
- **실습 환경 안내**: [https://docs.google.com/document/d/1Y0WzkcZvEqpdyq3ftU6r96EAgTDSOkMHiTRezgyn9BE/edit?tab=t.0#heading=h.h4paq5txnttj](https://docs.google.com/document/d/1Y0WzkcZvEqpdyq3ftU6r96EAgTDSOkMHiTRezgyn9BE/edit?tab=t.0#heading=h.h4paq5txnttj)
- **C++14 (cppreference)**: [https://en.cppreference.com/w/cpp/14](https://en.cppreference.com/w/cpp/14)
