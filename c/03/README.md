<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Control Flow

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Statements and Blocks

### 문장의 종류

- C89 문법이 정의하는 문장(statement)의 종류는 6가지

```text
statement:
    labeled-statement          ← identifier (label), case, default
    expression-statement
    compound-statement
    selection-statement        ← if, if-else, switch
    iteration-statement        ← for, while, do-while
    jump-statement             ← return, break, continue, goto
```

---

## Statements and Blocks (Cont'd - 1)

### 표현식 (Expressions)

- 연산자와 피연산자로 이루어져 값을 계산하는 식
- 평가 중 부수 효과(side effect, e.g., 대입, 증감 연산, 입출력)가 일어날 수 있음
- 평가 결과는 특정 타입의 값 또는 객체를 가리키는 *lvalue*이며, 결과가 없는(`void`) 표현식도 있음

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 6 --to 11 --no-comment"

---

## Statements and Blocks (Cont'd - 2)

### 표현식 문 (Expression Statements)

```text
expression-statement:
    expression(opt) ;
```

- 표현식(expression) 뒤에 세미콜론(`;`)을 붙인 문장으로, **표현식을 평가하고 그 값은 버림**
  - 표현식 문의 목적은 부수 효과(대입, 함수 호출 등)
- 표현식을 생략하고 세미콜론만 쓴 널 문장(null statement)도 허용
  - 문법의 `(opt)`는 생략 가능(optional)을 의미
  - 널 문장은 아무 동작도 하지 않음(e.g., 본문이 없는 반복문)

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 19 --to 25 --no-comment"

---

## Statements and Blocks (Cont'd - 3)

### 복합문 (Compound Statements, Blocks)

```text
compound-statement:
    { declaration-list(opt) statement-list(opt) }

declaration-list:
    declaration
    declaration-list declaration

statement-list:
    statement
    statement-list statement
```

- 중괄호(`{`, `}`)로 선언(declaration)과 문장을 묶은 형태이며 블록(block)이라고도 함
  - e.g., 함수 본문, `while` 문의 본문, `if` 문의 본문
- 복합문은 **문법상 문장 하나(a single statement)로 취급**되므로 문장 하나가 올 자리에 여러 문장을 쓸 수 있음
- 묶인 문장은 적힌 순서대로 실행됨
- C89에서 블록 안의 선언은 모든 문장보다 앞에 와야 함
- **복합문의 닫는 중괄호 뒤에는 세미콜론을 붙이지 않음**

---

## If-Else

### `if-else`

```text
selection-statement:
    if ( expression ) statement
    if ( expression ) statement else statement
```

- 표현식의 값이 `0`이 아니면 `if`의 하위 문장(substatement)을, `0`이면 `else`의 하위 문장을 실행
- 표현식은 생략할 수 없음(`expression(opt)`이 아닌 `expression`)
- 하위 문장 자리에는 6가지 문장 중 무엇이든 올 수 있음

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 37 --to 47 --no-comment"

---

## If-Else (Cont'd - 1)

### 모호성 (Ambiguity)

> 다음 코드에서 `else`는 어느 `if`와 짝을 이루는가?

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 51 --to 55 --no-comment"

- 들여쓰기만 보면 `else`는 첫 번째 `if`(`if (n > 0)`)와 짝인 것처럼 보임
- **실제로 `else`는 두 번째 `if`(`if (a > b)`)와 짝을 이룸**

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 59 --to 63 --no-comment"

---

## If-Else (Cont'd - 2)

### Dangling Else

```text
[...]: Denotes a construct parsed as one of six statement types.

if (expression) [if (expression) statement] else statement
if (expression) [if (expression) [expression-statement]] else [expression-statement]
```

- `else`를 생략할 수 있으므로 중첩된 `if`에서 `else`의 짝이 모호해지는 문제
- C 표준은 이 모호성을 다음 규칙으로 해소함

> An else is associated with the lexically immediately preceding else-less if that is in the same block (but not in an enclosed block).

- 파서가 가능한 한 긴 구문을 만드는 방향(longest match)으로 해석하는 것과 같은 결과
- **들여쓰기와 무관하게 `else`는 같은 블록에서 가장 가까운 짝 없는 `if`와 연결됨**

---

## If-Else (Cont'd - 3)

- 복합문으로 안쪽 `if`를 감싸 `else`가 바깥 `if`와 짝을 이루게 한 예

```text
if (expression) [compound-statement] else [expression-statement]
```

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 67 --to 71 --no-comment"

---

## Else-If

### 이진 탐색 (Binary Search)

- **정렬된 배열**에서 탐색 범위를 절반씩 줄이며 값을 찾는 방법
  - 원소가 *n*개이면 최대 약 $\log_2 n$번 비교로 끝남(선형 탐색은 최대 *n*번)

![center h:320](img/00-binsearch.png)

---

## Else-If (Cont'd)

- `else-if` 연쇄를 활용한 이진 탐색 구현
  - `else-if` 연쇄: 조건을 위에서부터 차례로 검사하여 처음으로 참인 분기만 실행
    - 마지막 `else`는 나머지 모든 경우를 처리

[//]: # "INCLUDE: ./c/03/src/00_binsearch.c"

---

## Switch

### `switch` 문

```text
selection-statement:
    switch ( expression ) statement

labeled-statement:
    case constant-expression : statement
    default : statement
```

- 표현식의 값과 일치하는 `case` 레이블로 분기하며, 일치하는 것이 없으면 `default`로 분기
- `case`, `default` 레이블은 `switch` 문 안에서만 사용 가능(식별자 레이블은 `goto`에서 사용)
- **`switch`의 표현식과 `case`의 상수 표현식은 정수 타입이어야 함**
  - 한 `switch` 안의 `case` 값은 서로 달라야 함

---

## Switch (Cont'd - 1)

- 본문이 문장 하나인 `switch` 문의 예

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 75 --to 83 --no-comment"

---

## Switch (Cont'd - 2)

### `switch` 문 - `case`와 `default`

[//]: # "INCLUDE: ./c/03/src/01_switch1.c"

- `switch`의 본문은 보통 여러 `case`와 `default`를 담기 위해 **복합문**을 사용
- 레이블은 분기할 위치만 표시하며 **실행 흐름을 끊지 않음**
  - 일치한 `case`부터 `switch` 끝까지 차례로 실행됨(fall-through)

---

## Switch (Cont'd - 3)

### `switch` 문 - `break`

```text
jump-statement:
    break ;
```

- `break`: 가장 가까운 `switch` 또는 반복문을 즉시 빠져나감
- 각 `case`의 끝에 `break`를 두어 fall-through를 막음

---

## Switch (Cont'd - 4)

- 각 `case`를 `break`로 끝낸 `switch` 문의 예

[//]: # "INCLUDE: ./c/03/src/02_switch2.c"

---

## Switch (Cont'd - 5)

### `switch` 문 해석 구조

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 97 --to 107 --no-comment"

---

## Switch (Cont'd - 6)

### `switch` 문 내 선언

- **선언은 문법상 문장이 아님**

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 112 --to 114 --no-comment"

- 복합문은 여러 선언과 문장을 사용할 수 있는 구조

```text
compound-statement:
    { declaration-list(opt) statement-list(opt) }
```

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 118 --to 121 --no-comment"

---

## Switch (Cont'd - 7)

### `switch` 문 - Multiple Case Labels

- `case`는 여러 번 사용될 수 있으며, 이는 각각 독립된 레이블문으로 구문 분석됨

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 129 --to 147 --no-comment"

---

## Switch (Cont'd - 8)

### `switch` 문 - `default`

- 표현식의 값이 어떤 `case`와도 일치하지 않으면 `default`로 분기(catch-all)
  - **`default`는 한 `switch`에 한 번만 사용 가능**
  - `default`가 없고 일치하는 `case`도 없으면 아무것도 실행하지 않음
- **`default`는 마지막에 두는 것이 관례**(아래는 중간에 둔 경우의 fall-through)

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 154 --to 166 --no-comment"

---

## Loops — While and For

### While, Do-While, and For

```text
iteration-statement:
    while ( expression ) statement
    do statement while ( expression ) ;
    for ( expression(opt) ; expression(opt) ; expression(opt) ) statement
```

- 조건(`for`는 두 번째 표현식)이 참인 동안 본문을 반복 실행
- `while`과 `do-while`은 조건 검사(test) 시점이 다름
  - `while`: 조건을 먼저 검사한 뒤 본문 실행(본문이 한 번도 실행되지 않을 수 있음)
  - `do-while`: 본문을 먼저 실행한 뒤 조건 검사(본문이 최소 한 번 실행됨)
- `for`는 세 표현식으로 구성되며 **각 표현식은 생략 가능**
  - 첫 번째: 반복 시작 전에 한 번만 평가(주로 초기화)
  - 두 번째: 본문 실행 전마다 평가하며 `0`이면 반복 종료(조건)
  - 세 번째: 본문 실행 후마다 평가(주로 갱신)
  - 두 번째 표현식을 생략하면 **`0`이 아닌 상수로 간주되어 항상 참**(e.g., `for (;;)`는 무한 반복)

---

## Loops — While and For (Cont'd - 1)

- 숫자 문자열을 정수로 변환하는 `atoi` 함수(version 2)
  - 2장의 `atoi`에 **앞쪽 공백 건너뛰기와 부호 처리**를 추가

[//]: # "INCLUDE: ./c/03/src/03_atoi.c"

---

## Loops — While and For (Cont'd - 2)

- 표준 함수 `atoi`(`stdlib.h`) 사용 예
  - 숫자가 아닌 문자를 만나면 변환을 멈추므로 `23 + (-13)`인 `10`을 출력

[//]: # "INCLUDE: ./c/03/src/04_atoi_example.c"

---

## Loops — While and For (Cont'd - 3)

- 셸 정렬(Shell sort): 간격(gap)만큼 떨어진 원소끼리 비교·교환하고, 간격을 절반씩 줄여 1이 될 때까지 반복하는 정렬
  - 세 겹의 `for` 반복문이 각각 간격 조절, 원소 순회, 교환을 담당

[//]: # "INCLUDE: ./c/03/src/05_shellsort.c"

![h:100 center](img/01-shellsort.png)

---

## Comma Operator (`,`)

- 쉼표로 구분한 표현식들을 **왼쪽부터 차례대로 평가**하는 연산자
  - 각 쉼표가 시퀀스 포인트이므로 왼쪽 항의 부수 효과는 오른쪽 항 평가 전에 완료됨
- 전체 표현식의 값과 타입은 **가장 오른쪽 항의 값과 타입**(왼쪽 항의 값은 버려짐)
- 주로 `for`의 첫 번째·세 번째 표현식에서 여러 변수를 함께 초기화·갱신할 때 사용

[//]: # "INCLUDE: ./c/03/src/06_comma.c"

---

## Comma Operator (`,`) (Cont'd - 1)

- 함수 전달인자 목록과 초기화자 목록의 쉼표는 연산자가 아닌 **구분자**
  - 이 위치에서 쉼표 연산자를 쓰려면 **괄호로 감싸야 함**

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 263 --to 265 --no-comment"

---

## Comma Operator (`,`) (Cont'd - 2)

- 문자열을 제자리에서 뒤집는 `reverse` 함수
  - 양 끝의 두 인덱스 `i`, `j`를 쉼표 연산자로 함께 갱신

[//]: # "INCLUDE: ./c/03/src/07_reverse.c"

- 쉼표 연산자는 서로 밀접한 표현식을 묶을 때만 사용(남용하면 가독성 저하)

---

## Loops — Do-While

### `do-while`

- **본문을 먼저 한 번 실행한 뒤** 조건이 참인 동안 반복
- 정수를 문자열로 바꾸는 `itoa` 함수
  - `n`이 `0`이어도 숫자 `'0'` 한 자리는 저장해야 하므로 `do-while`이 적합
  - 숫자를 낮은 자리부터 저장한 뒤 `reverse`로 뒤집음
  - `n = -n`은 가장 작은 음수(e.g., `-2147483648`)에서 오버플로우(미정의 동작)

---

## Loops — Do-While (Cont'd - 1)

- `do-while`을 사용한 `itoa` 구현

[//]: # "INCLUDE: ./c/03/src/08_itoa.c"

---

## Loops — Do-While (Cont'd - 2)

- 본문이 단일 문장일 때 중괄호를 생략하면 `while (...);` 부분이 본문 없는 `while` 문처럼 보임

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 232 --to 235 --no-comment"

- `do-while`은 **본문이 단일 문장이어도 중괄호를 사용**하는 것을 권장

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 239 --to 242 --no-comment"

---

## Break and Continue

- 반복문 안의 `break`는 조건 검사를 기다리지 않고 반복문을 즉시 빠져나감
- 문자열 끝의 공백·탭·줄바꿈 문자를 제거하는 `trim` 함수
  - 뒤에서부터 검사하다가 처음으로 공백류가 아닌 문자를 만나면 `break`

[//]: # "INCLUDE: ./c/03/src/09_trim.c"

---

## Break and Continue (Cont'd - 1)

### `continue`

```text
jump-statement:
    continue ;
```

- **반복문 안에서만 사용 가능**(`switch`에는 적용되지 않음)
- 가장 가까운 반복문의 본문 나머지를 건너뛰고 **루프 계속 지점(본문의 끝)으로 이동**
  - `while`과 `do-while`: 다음은 조건 검사
  - `for`: 다음은 세 번째 표현식 평가
- C 표준은 이 동작을 본문 끝의 레이블 `contin:`으로 가는 `goto contin;`과 같다고 정의함

![center](img/02-contin.png)

---

## Break and Continue (Cont'd - 2)

- 예외 조건을 먼저 걸러내면 본문의 들여쓰기 수준을 낮출 수 있음
- **남용하면 실행 흐름을 따라가기 어려워짐**

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 177 --to 181 --no-comment"
[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 185 --to 190 --no-comment"

---

## Goto and Labels

### `goto`

```text
jump-statement:
    goto identifier ;

labeled-statement:
    identifier : statement
```

- 레이블(`identifier:`)이 붙은 문장으로 즉시 이동
- **레이블은 `goto`와 같은 함수 안에 있어야 함**(레이블의 스코프는 함수 전체)

[//]: # "INCLUDE: ./c/03/src/10_goto.c"

---

## Goto and Labels (Cont'd)

- `goto`는 **이론적으로 필요하지 않음**
  - 모든 `goto`는 조건문, 반복문, 플래그 변수로 대체 가능
  - TCPL의 예제 코드도 `goto`를 사용하지 않음
- 중첩 반복문을 한 번에 빠져나갈 때는 `goto`가 간결함(`break`는 한 단계만 빠져나감)

[//]: # "INCLUDE: ./c/03/src/_snippet.c --from 202 --to 213 --no-comment"

---

## Appendix A. Grammar of `statement` in ANSI C (C89)

![center](img/03-statement1.png)

---

## Appendix A. Grammar of `statement` in ANSI C (C89) (Cont'd)

![center](img/04-statement2.png)

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §3 — "Control Flow"
- ANSI C (C89) §3.6 — "Statements"
- ANSI C (C89) §3.6.4.1 — "The if Statement"
