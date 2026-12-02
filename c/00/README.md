<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## 오리엔테이션

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## 프로그래밍

- 프로그래밍 언어로 프로그램을 작성하는 작업
  - 프로그램의 예: 카카오톡, YouTube, Chrome, 계산기

![center](img/01-programming-language.png)

---

## 프로그래밍 언어 등장 배경

- **CPU는 0과 1로 구성된 기계어(machine code)만 실행할 수 있음**

![center](img/02-cpu.png)

---

## 프로그래밍 언어 등장 배경 (Cont'd - 1)

- 기계어로 작성된 프로그램의 예

![center](img/03-machine-code.png)

---

## 프로그래밍 언어 등장 배경 (Cont'd - 2)

- 기계어 명령어 체계는 CPU 구조(architecture)마다 다름

![center](img/04-architecture.png)

---

## 프로그래밍 언어 등장 배경 (Cont'd - 3)

- 같은 프로그램을 CPU 구조별 기계어로 작성한 예

![center](img/05-machine-code-per-architecture.png)

---

## 프로그래밍 언어 등장 배경 (Cont'd - 4)

> 프로그래밍을 할 때, 복잡한 기계어 대신 **사람에게 익숙한 문자 체계**를 사용한다면?

![center](img/06-wondering.png)

---

## C (프로그래밍 언어)

- 1972년 벨 연구소의 데니스 리치(Dennis Ritchie)가 개발한 언어
  - 목적: DEC사의 PDP-11에서 동작할 운영체제(유닉스, UNIX) 개발
- 켄 톰슨(Ken Thompson)의 B(프로그래밍 언어)로부터 발전

![center](img/07-ritchie-and-thompson-with-pdp-11.png)

---

## C (프로그래밍 언어) (Cont'd - 1)

- **사용 빈도가 높은 언어 중 하나**
  - 2026년 TIOBE 지수(프로그래밍 언어 인기도 지표) 상위권

![center](img/08-tiobe-2026.png)

---

## C (프로그래밍 언어) (Cont'd - 2)

- **문법 요소가 적음**
  - C89의 키워드(예약어)는 32개
- C++, Java, C# 등 다수의 언어가 C의 문법을 계승(C 계열 언어)
  - C 학습은 다른 언어 학습 시 진입장벽을 낮춤

![h:400 center](img/09-books.png)

---

## 실습 환경

### Visual Studio Code

> Visual Studio Code is a lightweight but powerful source code editor which runs on your desktop and is available for **Windows**, **macOS** and **Linux**.

### GCC (GNU Compiler Collection)

> A compiler is a computer program that **translates computer code** written in one programming language (the source language) into another language (the target language).

![center](img/10-compiler.png)

---

## C 표준

- C의 역사
  - 1972, C was developed at AT&T Bell Labs
  - 1989, ANSI X3.159-1989 (C89)
  - 1990, ANSI C was adopted as ISO/IEC 9899:1990 (C90)
    - C89와 C90의 내용은 같음
  - 1999, ISO/IEC 9899:1999 (C99)
  - 이후 C11, C17, C23으로 개정
- **본 수업은 ANSI C (C89)를 사용**
  - 교재 TCPL(The C Programming Language, 2nd ed.)은 ANSI C 기준으로 작성됨

---

## 평가

|   구분   | 배점 |            비고            |
| :------: | :--: | :------------------------: |
| 중간고사 | 30%  |  필기시험(주관식/객관식)   |
| 기말고사 | 30%  |  필기시험(주관식/객관식)   |
|   과제   | 30%  | 레포트 1회, 프로그래밍 2회 |
|   출석   | 10%  |   4분의 1 이상 결석 시 F   |
|   합계   | 100% |                            |

> 공식 증빙 자료 제출 시 지각 또는 결석 출결 정정 가능

---

## 참고 자료 (References)

- **실습 환경 안내**: [https://docs.google.com/document/d/1Y0WzkcZvEqpdyq3ftU6r96EAgTDSOkMHiTRezgyn9BE/edit?tab=t.0#heading=h.rdnqfixbkadp](https://docs.google.com/document/d/1Y0WzkcZvEqpdyq3ftU6r96EAgTDSOkMHiTRezgyn9BE/edit?tab=t.0#heading=h.rdnqfixbkadp)
- **Visual Studio Code 다운로드**: [https://code.visualstudio.com/download](https://code.visualstudio.com/download)
- **GNU Compiler Collection (Wikipedia)**: [https://en.wikipedia.org/wiki/GNU_Compiler_Collection](https://en.wikipedia.org/wiki/GNU_Compiler_Collection)
- **TIOBE Index**: [https://www.tiobe.com/tiobe-index/](https://www.tiobe.com/tiobe-index/)
- **List of C-family Programming Languages (Wikipedia)**: [https://en.wikipedia.org/wiki/List_of_C-family_programming_languages](https://en.wikipedia.org/wiki/List_of_C-family_programming_languages)
- The C Programming Language, 2nd ed.(TCPL) — Brian W. Kernighan, Dennis M. Ritchie
