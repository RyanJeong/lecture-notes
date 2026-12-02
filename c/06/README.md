<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Structures

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Basics of Structures

- 구조체(structure): 서로 관련된 변수 여러 개(타입이 달라도 됨)를 **하나의 이름으로 묶은 타입**
- 구조체 선언은 **새로운 타입을 정의**함
  - e.g., 좌표의 `x`, `y`를 `struct point` 하나로 다룸

![center](img/00-coordinate.png)

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 2 --to 6 --no-comment"

- `struct`는 구조체 선언 키워드이며, 태그(structure tag)는 구조체 타입의 이름
- 태그는 생략할 수 있으며, 태그가 없는 구조체는 이름이 없으므로 선언한 자리에서만 변수를 만들 수 있음

---

## Basics of Structures (Cont'd - 1)

### 구조체 선언을 통해 정의한 구조체 타입 변수 선언

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 12 --to 15 --no-comment"

### 태그 없는 구조체 선언의 동작 방식

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 21 --to 24 --no-comment"

- 태그 없는 구조체 선언은 **매번 새로운 타입**이므로, 멤버가 같아도 서로 대입할 수 없음

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 30 --to 32 --no-comment"

---

## Basics of Structures (Cont'd - 2)

### 멤버 (Members)

- 멤버(member): 구조체 안에 선언된 변수
- **멤버와 태그는 일반 변수와 같은 이름을 사용할 수 있음**
  - 일반 식별자, 태그, 멤버는 서로 다른 이름 공간(name space)에 속하므로 문맥으로 구분됨

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 37 --to 40 --no-comment"

### 구조체 타입 변수 초기화

- 배열처럼 중괄호 안에 초기화자 목록(list of initializers)을 쉼표로 구분하여 나열
- 각 초기화자(initializer)는 **선언 순서대로** 멤버를 초기화

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 44 --to 46 --no-comment"

---

## Basics of Structures (Cont'd - 3)

### 중첩 구조체

![center](img/01-rect.png)

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 50 --to 55 --no-comment"

- 이미 정의된 구조체 타입을 멤버의 타입으로 사용한 형태
- `screen.pt1.x`처럼 `.`를 이어 써서 안쪽 멤버에 접근

---

## Basics of Structures (Cont'd - 4)

### 구조체 멤버 연산자 (Structure Member Operator) `.`

- 구조체 변수의 멤버는 `.`(dot) 연산자로 접근(`structure-name.member`)

[//]: # "INCLUDE: ./c/06/src/_snippet.c  --from 63 --to 69 --no-comment"

---

## Structures and Functions

- 구조체에 사용할 수 있는 연산
  - 같은 타입 구조체 간 대입(복사), 함수 전달인자로 전달, 함수에서 반환
  - 주소 얻기(`&`)
  - 멤버 접근(`.`)
- **비교(`==`)를 포함한 그 외 연산은 허용되지 않으므로**, 필요하면 **함수로 구현**해야 함
- `struct point`, `struct rect`를 다루는 함수로 구조체를 함수에 전달하는 세 가지 방법을 비교

[//]: # "INCLUDE: ./c/06/src/00_struct_func.c --from 2 --to 10 --no-comment"

---

## Structures and Functions (Cont'd - 1)

### 구조체의 각 멤버를 개별 인자로 함수에 전달 (Pass Components Separately)

[//]: # "INCLUDE: ./c/06/src/00_struct_func.c --from 14 --to 25 --no-comment"

- 매개변수 `x`와 멤버 `temp.x`는 이름 공간이 달라 **충돌하지 않음**
  - 같은 이름을 써서 매개변수가 어느 멤버에 대응하는지 드러낼 수 있음
- 멤버가 많으면 매개변수도 그만큼 늘어나 **호출부를 읽기 어려워짐**

---

## Structures and Functions (Cont'd - 2)

### 구조체 전체를 함수에 전달 (Pass an Entire Structure)

[//]: # "INCLUDE: ./c/06/src/00_struct_func.c --from 29 --to 42 --no-comment"

- 멤버를 하나씩 전달하는 대신 구조체 전체를 전달인자로 전달
- 구조체는 값으로 전달되므로 `addpoint`의 `p1`은 복사본이며, 수정해도 호출한 쪽의 변수는 바뀌지 않음
- 크기가 큰 구조체를 전달하면 **전체를 복사하는 비용**이 큼(e.g., `int` 256개를 담은 `struct iarray`는 1024 bytes)

---

## Structures and Functions (Cont'd - 3)

### 구조체의 포인터를 함수에 전달 (Pass a Pointer)

[//]: # "INCLUDE: ./c/06/src/00_struct_func.c --from 48 --to 52 --no-comment"

- 구조체를 가리키는 포인터만 전달하므로 구조체 크기와 무관하게 포인터 하나만 복사됨
  - 객체 포인터 크기는 보통 가리키는 타입과 무관(ILP32는 4 bytes, LP64·LLP64는 8 bytes)
- 큰 구조체는 **포인터로 전달하는 것이 일반적으로 유리**하며, 함수가 원본을 수정할 수도 있음

---

## Structures and Functions (Cont'd - 4)

- 값 전달과 포인터 전달 시 매개변수 크기 비교(주석은 LP64 기준)

[//]: # "INCLUDE: ./c/06/src/01_cmp_struct_value_ptr.c"

---

## Structures and Functions (Cont'd - 5)

### 구조체 멤버 연산자 (Structure Member Operator) `->`

- 구조체를 가리키는 포인터 `p`로 멤버에 접근할 때는 `->`(arrow) 연산자 사용(`p->member`)

#### `(*pt).x`

- 가장 높은 우선순위의 연산자는 네 가지: `()`, `[]`, `.`, `->`
- `.`가 `*`보다 우선순위가 높으므로 괄호 없는 `*pt.x`는 `*(pt.x)`로 묶임
  - `pt`는 구조체가 아니라 포인터이므로 `pt.x`는 컴파일 오류
- 따라서 `(*pt).x`처럼 괄호가 필요함

#### `pt->y`

- `pt->y`는 `(*pt).y`와 같으며 괄호 없이 간결하게 쓸 수 있음

---

## Structures and Functions (Cont'd - 6)

### Operator Precedence with Struct Pointers

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 74 --to 77 --no-comment"
[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 83 --to 94 --no-comment"

---

## Arrays of Structures

### C 예약어 (Keywords) 입력 빈도를 계산하는 프로그램

- 예약어 배열과 빈도 배열, 두 개의 평행 배열로 구현할 수 있음

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 101 --to 102 --no-comment"

- 평행 배열(parallel arrays): 같은 인덱스의 원소끼리 하나의 데이터를 이루는 여러 배열
- **평행 배열은 관련 데이터가 서로 다른 배열에 흩어져 있음**
  - 정렬·삽입 시 모든 배열을 같은 방식으로 함께 수정해야 함
  - 함수에 전달할 때도 모든 배열을 전달인자로 넘겨야 함
- 구조체 배열을 사용하면 관련 데이터를 **하나의 원소로 묶어** 다룰 수 있음

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 106 --to 109 --no-comment"

---

## Arrays of Structures (Cont'd - 1)

### 구조체 배열 초기화

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 113 --to 115 --no-comment"

- *n*차원 배열처럼 중괄호로 둘러싸인 초기화자 목록 사용
  - 초기화자들은 차례로 각 원소의 멤버를 초기화
  - `keytab[0].word`는 `"auto"`의 첫 문자를 가리키는 포인터, `keytab[0].count`는 `0`
- 원소마다 중괄호로 묶으면 읽기 쉽고 개수가 어긋나는 실수를 막을 수 있음

[//]: # "INCLUDE: ./c/06/src/keyword/key.c --from 6 --to 15 --no-comment"

---

## Arrays of Structures (Cont'd - 2)

### `sizeof`

```text
sizeof object
sizeof(type name)
```

- 객체 또는 타입의 크기(바이트 수)를 구하는 단항 연산자
  - 결과 타입은 `size_t`(`stddef.h`에 정의된 무부호 정수 타입)
- C89에서 결과는 **컴파일 시점에 결정**되는 상수
- `sizeof`로 배열 원소 수를 계산하면 원소를 추가·삭제해도 개수를 직접 고칠 필요가 없음

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 119 --to 120 --no-comment"

- 두 번째 방법은 원소 타입이 바뀌어도 수정할 필요가 없음

---

## Arrays of Structures (Cont'd - 3)

```text
|-- bsearch.c
|-- getch.c   # NB: Reuse previously implemented file
|-- getword.c
|-- key.c
|-- key.h
`-- main.c
```

[//]: # "INCLUDE: ./c/06/src/keyword/Makefile --reference"
[//]: # "INCLUDE: ./c/06/src/keyword/getch.c --reference"

---

## Arrays of Structures (Cont'd - 4)

- `key.h`

[//]: # "INCLUDE: ./c/06/src/keyword/key.h"

---

## Arrays of Structures (Cont'd - 5)

- `key.c`

[//]: # "INCLUDE: ./c/06/src/keyword/key.c"

---

## Arrays of Structures (Cont'd - 6)

- `getword.c`

[//]: # "INCLUDE: ./c/06/src/keyword/getword.c --to 9"

---

## Arrays of Structures (Cont'd - 7)

[//]: # "INCLUDE: ./c/06/src/keyword/getword.c --from 11"

---

## Arrays of Structures (Cont'd - 8)

- `bsearch.c`

[//]: # "INCLUDE: ./c/06/src/keyword/bsearch.c --to 4 --from 6 --to 7 --from 9 --to 13"

---

## Arrays of Structures (Cont'd - 9)

[//]: # "INCLUDE: ./c/06/src/keyword/bsearch.c --from 15"

---

## Arrays of Structures (Cont'd - 10)

- `main.c`

[//]: # "INCLUDE: ./c/06/src/keyword/main.c --to 15"

---

## Arrays of Structures (Cont'd - 11)

[//]: # "INCLUDE: ./c/06/src/keyword/main.c --from 17"

---

## Arrays of Structures (Cont'd - 12)

### 메모리 정렬 규칙 (Memory Alignment)

- 정렬 요구사항(alignment): 타입별로 객체가 놓일 수 있는 주소의 배수(e.g., x86-64에서 `int`는 4의 배수)
- **각 멤버는 자신의 정렬 요구사항을 만족하는 주소에 배치됨**
  - 맞지 않으면 그 주소가 될 때까지 바이트를 건너뜀(padding)
- 구조체 크기는 가장 큰 정렬 요구사항의 배수가 되도록 끝에도 패딩이 붙음
- 정렬과 패딩의 구체적 규칙은 구현 정의

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 124 --to 128 --no-comment"

![center](img/02-memory-alignment.png)

---

## Arrays of Structures (Cont'd - 13)

### 메모리 정렬 규칙을 활용한 예 - 메모리 절약

- 아래 두 구조체는 멤버 구성이 같지만 선언 순서에 따라 패딩이 달라 크기가 다름
  - x86-64 GCC: `sic` 12 bytes, `sci` 8 bytes

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 132 --to 142 --no-comment"

![center](img/03-memory-alignment.png)

---

## Arrays of Structures (Cont'd - 14)

- `sci`의 메모리 배치

![center](img/04-memory-alignment.png)

---

## Arrays of Structures (Cont'd - 15)

### 구조체 반환 타입

- 반환 타입이 길면(e.g., 구조체 포인터) 함수 이름이 눈에 잘 띄지 않음

[//]: # "INCLUDE: ./c/06/src/keyword/bsearch.c --from 6 --to 7 --no-comment"

- 다음과 같은 형태를 사용하면 반환 타입과 이름을 확실히 구분할 수 있음

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 146 --to 148 --no-comment"

---

## Self-referential Structures

- 예약어 빈도 프로그램은 **찾을 단어가 미리 정해진 경우**였음
  - 예약어를 **오름차순**으로 초기화해 두고 이진 탐색을 사용함
- 입력에 나오는 모든 단어의 빈도를 세려면 어떤 단어가 올지 미리 알 수 없음
  - 단어가 올 때마다 선형 탐색(linear search)하면 전체 실행 시간이 단어 수의 제곱에 비례(quadratic)함
- **해결 방안**: 단어가 들어올 때마다 정렬된 위치에 삽입하여 항상 정렬된 상태를 유지
  - **이진 탐색 트리**(binary search tree)를 사용하면 삽입과 탐색을 모두 빠르게 수행할 수 있음

---

## Self-referential Structures (Cont'd - 1)

### 노드 (Nodes)

- 트리(tree): 노드(node)와 간선(edge)으로 구성된 계층 구조
  - 하나의 루트(root) 노드에서 시작하여 부모-자식 관계를 이룸
  - 순환(cycle)이 없으며, 두 노드를 잇는 경로는 하나뿐임
- 단어 빈도 프로그램은 서로 다른 단어마다 노드 하나를 만들고, 간선은 포인터로 표현
- 노드 하나가 담는 정보

```text
a pointer to the text of the word
a count of the number of occurrences
a pointer to the left child node
a pointer to the right child node
```

- **각 노드는 자식(children)을 최대 두 개 가짐**
  - 자식이 최대 두 개인 트리를 이진 트리(binary tree)라고 부름

---

## Self-referential Structures (Cont'd - 2)

### 이진 트리 (Binary Tree)

- 이진 탐색 트리(binary search tree)의 성질
  1. 왼쪽 부분 트리(subtree)의 단어는 모두 현재 노드의 단어보다 사전 순으로 앞섬
  2. 오른쪽 부분 트리의 단어는 모두 현재 노드의 단어보다 사전 순으로 뒤섬
- 문장 "now is the time for all good men to come to the aid of their party"의 단어를 차례로 삽입한 결과

![center](img/05-binary-tree.png)

---

## Self-referential Structures (Cont'd - 3)

- 새 단어가 트리에 있는지 확인하는 과정(재귀적으로 수행)
    1. 루트 노드의 단어와 새 단어를 비교
    2. 서로 일치하면 이미 입력된 단어
    3. 새 단어가 사전 순으로 앞에 있으면 왼쪽 부분 트리로 이동 후 다시 비교
    4. 새 단어가 사전 순으로 뒤에 있으면 오른쪽 부분 트리로 이동 후 다시 비교
    5. 탐색을 마칠 때까지 찾지 못하면 트리에 존재하지 않는 단어
       (탐색에 실패해 현재 가리키는 빈 공간은 **새 단어가 트리에 등록될 경우 노드가 새로 추가될 위치**임)

---

## Self-referential Structures (Cont'd - 4)

### 자기 참조 구조체

- 자기 참조 구조체: 자신과 같은 타입의 구조체를 가리키는 포인터를 멤버로 갖는 구조체

[//]: # "INCLUDE: ./c/06/src/word_freq/tree.h --from 5 --to 10 --no-comment"

- 태그 `tnode`가 나타난 시점부터 닫는 중괄호까지 `struct tnode`는 크기를 모르는 불완전 타입(incomplete type)
  - 닫는 중괄호에서 정의가 끝나야 완전 타입(complete type)이 됨
- 자기 자신과 같은 타입의 멤버(`struct tnode left;`)는 허용되지 않음
  - 불완전 타입은 **크기를 알 수 없으므로** 객체를 만들 수 없음
- **자기 자신을 가리키는 포인터 멤버는 허용됨**
  - 포인터 자체의 크기는 정해져 있으므로 불완전 타입을 가리키는 포인터도 선언 가능

---

## Self-referential Structures (Cont'd - 5)

### `alloc` 함수의 문제점

[//]: # "INCLUDE: ./c/05/src/alloc/alloc.h --reference"
[//]: # "INCLUDE: ./c/05/src/alloc/alloc.c --from 4 --to 22 --no-comment"

---

## Self-referential Structures (Cont'd - 6)

> How does it meet the requirement of most real machines that objects of certain types must satisfy alignment restrictions (for example, integers often must be located at even addresses)?

- `alloc`은 바이트 수만 전달받으므로 반환하는 위치가 정렬 요구사항을 만족한다는 보장이 없음

> What declarations can cope with the fact that an allocator must necessarily return different kinds of pointers?

- `alloc`의 반환 타입은 `char *`로 고정되어 다른 타입의 포인터로 쓰려면 캐스트가 필요함

[//]: # "INCLUDE: ./c/05/src/alloc/alloc.c --from 26 --to 31 --no-comment"

- 추가 문제: 스택 방식이므로 할당의 역순으로만 해제할 수 있음
  - 트리 노드처럼 해제 순서를 예측할 수 없는 객체에는 쓸 수 없음

---

## Self-referential Structures (Cont'd - 7)

### 표준 동적 저장공간 할당기

- 선언은 `stdlib.h` 헤더에 있으며, 반환하는 포인터는 모든 타입의 정렬 요구사항을 만족함

```text
void *malloc(size_t n);
void *calloc(size_t n, size_t size);
void free(void *p);
```

- `malloc(n)`
  - 힙 영역에 `n` 바이트 크기의 초기화되지 않은 메모리 블록을 할당
  - 성공 시 해당 블록의 시작 주소를, 실패 시 `NULL`을 반환
- `calloc(n, size)`
  - 힙 영역에 `n` × `size` 바이트 크기의 0으로 초기화된 메모리 블록을 할당
  - 성공 시 해당 블록의 시작 주소를, 실패 시 `NULL`을 반환

---

## Self-referential Structures (Cont'd - 8)

- `free(p)`
  - `p`가 메모리 관리 함수(`malloc`, `calloc`, `realloc`)에서 반환된 포인터일 경우, 이를 해제
  - 메모리 관리 함수가 반환하지 않은 포인터나 이미 해제된 포인터를 전달하면 미정의 동작
  - `free(p)` 이후 `p`가 가리키던 메모리에 접근하면 미정의 동작
  - `free(NULL)`은 아무 동작도 하지 않음
- 메모리 관리 함수는 `void *`를 반환하므로 **어떤 객체 포인터 타입에도 대입 가능**

---

## Self-referential Structures (Cont'd - 9)

- `malloc`으로 `int` 5개 크기의 배열을 할당하고 사용 후 해제하는 예

[//]: # "INCLUDE: ./c/06/src/02_heap_example.c"

---

## Self-referential Structures (Cont'd - 10)

- 입력된 모든 단어의 빈도를 세는 프로그램(이진 탐색 트리 사용)

```text
.
|-- getch.c   # NB: Reuse previously implemented file
|-- getword.c # NB: Reuse previously implemented file
|-- main.c
|-- strdup.c
|-- tree.c
`-- tree.h
```

[//]: # "INCLUDE: ./c/06/src/word_freq/Makefile --reference"
[//]: # "INCLUDE: ./c/06/src/word_freq/getch.c --reference"
[//]: # "INCLUDE: ./c/06/src/word_freq/getword.c --reference"

---

## Self-referential Structures (Cont'd - 11)

- `tree.h`

[//]: # "INCLUDE: ./c/06/src/word_freq/tree.h"

---

## Self-referential Structures (Cont'd - 12)

- `tree.c`

[//]: # "INCLUDE: ./c/06/src/word_freq/tree.c --to 21"

---

## Self-referential Structures (Cont'd - 13)

[//]: # "INCLUDE: ./c/06/src/word_freq/tree.c --from 23"

---

## Self-referential Structures (Cont'd - 14)

- `strdup.c`

[//]: # "INCLUDE: ./c/06/src/word_freq/strdup.c"

---

## Self-referential Structures (Cont'd - 15)

- `main.c`

[//]: # "INCLUDE: ./c/06/src/word_freq/main.c --to 8"

---

## Self-referential Structures (Cont'd - 16)

[//]: # "INCLUDE: ./c/06/src/word_freq/main.c --from 10"

---

## Table Lookup

- 테이블 탐색: 이름(key)으로 연관된 정보를 찾는 작업
  - e.g., 데이터베이스, 컴파일러의 기호 테이블, 전처리기의 매크로 테이블

### 간단한 매크로 처리기 구현

- `install(s, t)`: 식별자 `s`와 대치할 문자열 `t`를 매크로 처리기 내부 테이블에 등록
  - 식별자와 문자열은 하나의 노드에 기록되며, **연결 리스트(linked list) 자료구조**로 관리
- `lookup(s)`: 식별자 `s`가 내부 테이블에 등록된 상태인지 탐색:
  - 식별자 `s`가 내부 테이블에 존재할 경우 등록된 레코드를 가리키는 포인터 반환
  - 식별자 `s`가 내부 테이블에 존재하지 않을 경우 `NULL` 반환

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 152 --to 153 --no-comment"

---

## Table Lookup (Cont'd - 1)

### 연결 리스트 (Linked List)

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.h --from 5 --to 9 --no-comment"

- 연결 리스트: 각 노드가 다음 노드를 가리키는 포인터를 갖는 **선형 구조**
  - 노드가 메모리에 연속으로 놓일 필요가 없음
- 매크로 처리기의 노드는 이름(`name`), 대치 문자열(`defn`), 다음 노드 포인터(`next`)로 구성
- `next`가 `NULL`이면 리스트의 마지막 노드

---

## Table Lookup (Cont'd - 2)

### 해시 탐색 (Hash Search)

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 19 --to 22 --no-comment"

- 해시 함수(hash function): 임의의 데이터를 **음수가 아닌 정수**(해시 값)로 변환하는 함수
- 해시 탐색: 해시 값을 배열의 인덱스로 사용해 탐색 범위를 한 칸으로 줄이는 방법
- `hash`는 이름(`char *s`)을 `0` ~ `HASHSIZE - 1` 범위의 정수로 변환하여 **포인터 배열 `hashtab`의 인덱스**로 사용
  - `hashtab`의 각 원소는 해시 값이 같은 이름들의 연결 리스트에서 첫 노드를 가리킴

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 10 --to 10 --no-comment"

![center](img/06-linked-list.png)

---

## Table Lookup (Cont'd - 3)

### 매크로 처리기의 탐색 과정

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 27 --to 38 --no-comment"

- 해시 값으로 리스트 하나를 바로 고른 뒤, 그 리스트만 선형 탐색함

---

## Table Lookup (Cont'd - 4)

### 매크로 처리기의 등록 과정

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 48 --to 61 --no-comment"

- `lookup`으로 `name`을 가진 노드가 있는지 확인
  - 있으면 기존 대치 문자열(`defn`)을 `free`로 해제
  - 없으면 새 노드를 동적 할당하고 `name`을 복사해 저장한 뒤, 리스트의 **맨 앞**에 연결
- 노드의 `defn`에 새 대치 문자열의 복사본을 저장
- 메모리 할당에 실패하면 `NULL` 반환

---

## Table Lookup (Cont'd - 5)

- 매크로 처리기

```text
.
|-- itoa.c    # NB: Reuse previously implemented file
|-- main.c
|-- strdup.c  # NB: Reuse previously implemented file
|-- table.c
`-- table.h
```

[//]: # "INCLUDE: ./c/06/src/table_lookup/Makefile --reference"
[//]: # "INCLUDE: ./c/06/src/table_lookup/itoa.c --reference"
[//]: # "INCLUDE: ./c/06/src/table_lookup/strdup.c --reference"

---

## Table Lookup (Cont'd - 6)

- `table.h`

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.h"

---

## Table Lookup (Cont'd - 7)

- `table.c`

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --to 8 --from 10 --to 10 --from 12 --to 17 --from 19 --to 22 --from 24 --to 24"

---

## Table Lookup (Cont'd - 8)

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 27 --to 38"

---

## Table Lookup (Cont'd - 9)

[//]: # "INCLUDE: ./c/06/src/table_lookup/table.c --from 41 --to 46 --from 48 --to 61 --from 63"

---

## Table Lookup (Cont'd - 10)

- `main.c`

[//]: # "INCLUDE: ./c/06/src/table_lookup/main.c --to 14"

---

## Table Lookup (Cont'd - 11)

[//]: # "INCLUDE: ./c/06/src/table_lookup/main.c --from 16"

---

## Typedef

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 163 --to 167 --no-comment"

- `typedef`: **이미 존재하는 타입**에 새 이름(별칭)을 붙이는 선언
  - **새로운 타입을 만들지 않음**(`Length`와 `int`는 같은 타입)
- 새로 선언한 이름은 타입 이름처럼 사용

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 171 --to 176 --no-comment"

---

## Typedef (Cont'd - 1)

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 189 --to 191 --no-comment"

- `typedef`는 문법상 `extern`, `static`과 같은 저장 클래스 지정자(storage class specifier)로 분류됨
  - 저장 기간이나 연결성과는 무관하며 문법상의 분류일 뿐임(4장 표 참고)
  - 새 이름은 변수 선언에서 변수 이름이 오는 자리에 씀
- 새 이름은 다른 이름과 구분되도록 **대문자로 시작**하는 것이 관례(TCPL)
  - 접미사 `_t`는 POSIX가 예약하므로 POSIX 환경에서는 피함

---

## Typedef (Cont'd - 2)

- 복잡한 타입에 `typedef`를 활용한 예

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 201 --to 212 --no-comment"

---

## Typedef (Cont'd - 3)

- `typedef`는 텍스트 치환인 `#define`과 달리 컴파일러가 처리
  - `#define`으로 표현할 수 없는 타입(e.g., 함수 포인터 타입)도 정의 가능
- 데이터 모델마다 다른 타입 선택을 한 곳에 모아 이식성을 높일 수 있음(아래 `U32`)

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 233 --to 236 --no-comment"
[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 244 --to 251 --no-comment"

---

## Unions

- 공용체(union): 여러 타입의 멤버가 **같은 저장 공간을 공유**하는 타입
  - 한 시점에는 마지막으로 저장한 멤버의 값만 의미가 있음
- **구조체의 멤버는 각자 공간을 갖지만, 공용체의 멤버는 공간을 공유함**
  - 공용체의 크기는 가장 큰 멤버를 담을 수 있는 크기(정렬 패딩 포함)
  - **모든 멤버의 오프셋이 0**이므로 모든 멤버의 주소가 같음
- 선언 문법, 멤버 접근(`.`, `->`), 허용되는 연산은 구조체와 같음
  - 구조체 안에 공용체를 멤버로 두거나 그 반대도 가능
- C89에서 공용체는 **첫 번째 멤버**로만 초기화할 수 있음

---

## Unions (Cont'd - 1)

- 아래 주석의 값은 little-endian(x86-64) 기준이며, 바이트 순서가 다른 기계에서는 다름

[//]: # "INCLUDE: ./c/06/src/03_union.c --from 6 --to 15 --no-comment"

![center](img/07-union.png)

---

## Unions (Cont'd - 2)

- 컴파일러의 기호 테이블처럼 타입이 다른 값을 한 배열에 담는 프로그램

[//]: # "INCLUDE: ./c/06/src/04_manage_identifiers.c --to 16"

- 값의 타입과 관계없이 **공용체 멤버 `u` 하나**에 저장
- 현재 저장된 값의 타입을 별도의 멤버(`utype`)로 기록해야 함
- 마지막으로 저장한 멤버와 다른 멤버로 읽으면 결과는 구현 정의(C89)

---

## Unions (Cont'd - 3)

[//]: # "INCLUDE: ./c/06/src/04_manage_identifiers.c --from 18"

- `utype`의 값에 따라 알맞은 멤버(`ival`, `fval`, `sval`)를 골라 읽음

---

## Bit-Fields

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 255 --to 258 --no-comment"

- 켜짐·꺼짐 상태 여러 개를 객체 하나의 비트로 표현하면 메모리를 절약할 수 있음
  - e.g., 4바이트 `int` 하나로 상태 32개를 표현
- 비트 연산과 마스크로 상태 세 개를 다루는 예

[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 262 --to 264 --no-comment"
[//]: # "INCLUDE: ./c/06/src/_snippet.c --from 270 --to 277 --no-comment"

---

## Bit-Fields (Cont'd - 1)

- 비트 필드(bit-field): 비트 수를 지정한 구조체 멤버
  - 마스크 연산 없이 `flags.is_extern = 1;`처럼 멤버로 접근
- 콜론 뒤의 숫자는 비트 폭(width)
- 비트 필드의 저장 단위, 배치 순서, 저장 단위 경계를 넘는지 여부는 구현 정의
- `int` 비트 필드의 부호 유무도 구현 정의이므로 **`unsigned int`를 사용**하는 것이 관례
- 비트 필드는 주소를 가질 수 없으므로 `&` 연산과 비트 필드 배열은 사용할 수 없음

[//]: # "INCLUDE: ./c/06/src/05_manage_identifiers_advanced.c --from 6 --to 19 --no-comment"

---

## Bit-Fields (Cont'd - 2)

- 이름 없는 비트 필드는 그 폭만큼 비트를 건너뜀(padding)

[//]: # "INCLUDE: ./c/06/src/06_bit_field1.c --from 4 --to 15 --no-comment"

![center](img/08-bit-field.png)

---

## Bit-Fields (Cont'd - 3)

- 폭이 0인 이름 없는 비트 필드는 다음 비트 필드를 새 저장 단위의 경계에서 시작하게 함(alignment)

[//]: # "INCLUDE: ./c/06/src/07_bit_field2.c --from 4 --to 15 --no-comment"

![center](img/09-bit-field.png)

---

## Bit-Fields (Cont'd - 4)

- 부호 타입 비트 필드는 최상위 비트가 부호 비트가 되므로 값이 음수가 될 수 있음
  - e.g., GCC에서 4비트 `int` 비트 필드에 `0x0F`를 저장하면 `-1`

[//]: # "INCLUDE: ./c/06/src/08_bit_field3.c --from 6 --to 12 --no-comment"

- 비트 필드의 배치 방향과 저장 단위 경계는 구현 정의
  - 외부 데이터 형식(e.g., 하드웨어 레지스터)의 비트 위치를 맞추면 이식성이 없음

---

## Appendix A. `bsearch`

![center](img/10-bsearch.png)

---

## Appendix B. `qsort`

![center](img/11-qsort.png)

---

## Appendix C. Example Program Using `qsort` and `bsearch`

[//]: # "INCLUDE: ./c/06/src/09_bsearch.c --to 9"

---

## Appendix C. Example Program Using `qsort` and `bsearch` (Cont'd)

[//]: # "INCLUDE: ./c/06/src/09_bsearch.c --from 11"

---

## Appendix D. `volatile`

- 프로그램의 일반 실행 흐름 밖에서 값이 바뀔 수 있는 객체임을 컴파일러에 알리는 타입 한정자(type qualifier)
  - e.g., 하드웨어가 바꾸는 장치 레지스터, 시그널 핸들러가 바꾸는 변수
  - 컴파일러는 `volatile` 객체에 대한 읽기·쓰기를 코드에 적힌 대로 매번 수행
    - **생략하거나 레지스터 값으로 대신하지 않음**
- 주요 사용 사례:
  1. **메모리 맵 I/O 레지스터** — 하드웨어가 언제든 값을 변경할 수 있는 레지스터
  2. **시그널 핸들러** — 시그널 핸들러에서 수정되는 외부 변수
  3. **`setjmp`/`longjmp`** — 비지역 분기 이후에도 올바른 값을 보장해야 하는 변수
- `volatile`은 원자성(atomicity)이나 스레드 안전성(thread safety)을 보장하지 않음

---

## Appendix D. `volatile` (Cont'd - 1)

[//]: # "INCLUDE: ./c/06/src/10_volatile_example.c --to 10"

---

## Appendix D. `volatile` (Cont'd - 2)

[//]: # "INCLUDE: ./c/06/src/10_volatile_example.c --from 12"

- `g_done`은 시그널 핸들러 `handle_sigint`가 수정하는 외부 변수
  - 시그널 핸들러와 공유하는 변수에 C 표준이 보장하는 타입은 `volatile sig_atomic_t`
- `volatile`이 없으면 최적화 시 컴파일러가 `g_done`을 한 번만 읽을 수 있음
  - 이유: 루프 안에 `g_done`을 바꾸는 코드가 없음
  - **이 경우 시그널을 받아도 루프가 끝나지 않음**
- `volatile`로 선언하면 반복할 때마다 `g_done`을 메모리에서 다시 읽음

---

## Appendix E. Index vs Pointer `binsearch`

- 3장에서 공부한 `binsearch`는 인덱스 기반, 6장에서 공부한 `binsearch`는 포인터 기반임
  - 인덱스: **닫힌 구간** `[low, high]`, `high = n - 1`, 반복 조건 `low <= high`
  - 포인터: **반열린 구간** `[low, high)`, `high = &tab[n]`, 반복 조건 `low < high`

[//]: # "INCLUDE: ./c/03/src/00_binsearch.c"

---

## Appendix E. Index vs Pointer `binsearch` (Cont'd - 1)

### `mid` 계산식: `(low + high) / 2` vs `low + (high - low) / 2`

- **포인터끼리는 더할 수 없음**
  - C는 `포인터 + 포인터` 연산을 **정의하지 않음**
  - `포인터 + 포인터`는 의미가 없어 컴파일 에러, `포인터 - 포인터`만 합법
  - 따라서 포인터 버전은 `low + (high - low) / 2` 형태만이 유일하게 성립함
- **정수 오버플로우 방지**
  - `low + high`는 두 값이 매우 클 때 오버플로우가 발생해 `mid`가 음수가 될 수 있음
  - 인덱스 범위 `0 <= low <= high`에서는 `low + (high - low) / 2`가 덧셈 오버플로우를 피함
  - 포인터 차이 `high - low`는 같은 배열 객체 안에서만 유효하고, 차이가 `ptrdiff_t`로 표현 가능해야 함

---

## Appendix E. Index vs Pointer `binsearch` (Cont'd - 2)

### `high` 경계: `n - 1` vs `&tab[n]`

- 인덱스 버전: 닫힌 구간 `[low, high]`
  - `high = n - 1`: 마지막 **유효 인덱스**, 양 끝이 모두 탐색 대상
  - `mid` 제외 시 한 칸 건너뜀(`high = mid - 1`)
  - 반복 조건은 `low <= high`
- 포인터 버전: 반열린 구간 `[low, high)`
  - `high = &tab[n]`: 마지막 원소의 다음(past-the-end), 역참조하지 않는 경계 표식
  - `high`가 배타적(exclusive)이므로 `high = mid`만으로 `mid`가 제외됨
  - 반복 조건은 `low < high`
- `&tab[n]`(반열린)을 택하는 이유:
  1. "끝의 다음"은 반열린 구간의 상한과 정확히 일치(C 표준이 만드는 것을 허용하는 포인터)
  2. `high = mid - 1`을 쓰지 않으므로 `&tab[-1]` 같은 **배열 시작 이전 포인터**(미정의 동작) 생성을 회피
  3. 불변식 `low <= mid < high`가 항상 성립하므로 `high = mid`가 상한을 **엄격히** 줄여 **종료를 보장**

---

## Appendix E. Index vs Pointer `binsearch` (Cont'd - 3)

### 무한 루프: 닫힌 구간에 `high = mid`를 잘못 결합하면

- `v = {10, 20, 30}`, `n = 3`, `x = 5`(모든 값보다 작음)로 추적한다고 가정

[//]: # "INCLUDE: ./c/06/src/11_wrong_binsearch.c"

---

## Appendix E. Index vs Pointer `binsearch` (Cont'd - 4)

```text
 low high mid v[mid]   test         update
  0   2   1    20      x < v[mid]   high = mid = 1
  0   1   0    10      x < v[mid]   high = mid = 0
  0   0   0    10      x < v[mid]   high = mid = 0   (no change!)
  0   0   0    10      x < v[mid]   ... loops forever
```

- 닫힌 `[low, high]` + `low <= high` + `high = mid` (**무한 루프**)
  - `low == high`인 한 원소 구간에서 `mid == low == high`

---

## Appendix E. Index vs Pointer `binsearch` (Cont'd - 5)

### 올바른 두 버전은 항상 종료함 (같은 입력 `x = 5`)

```text
[index]  closed [low, high],  high = mid - 1,  while (low <= high)

 low high mid   test         update
  0   2   1     x < v[mid]   high = mid - 1 = 0
  0   0   0     x < v[mid]   high = mid - 1 = -1

  low <= high is false    →   return -1
```

- 닫힌 `[low, high]` + `low <= high` + `high = mid - 1` (정상)

```text
[pointer]  half-open [low, high),  high = mid,  while (low < high)

 low high mid   test         update
  0   3   1     x < v[mid]   high = mid = 1
  0   1   0     x < v[mid]   high = mid = 0

  low < high is false    →   return NULL
```

- 반열린 `[low, high)` + `low < high` + `high = mid` (정상)

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §6 — "Structures"
- The C Programming Language, 2nd ed.(TCPL) §B5 — "Utility Functions: <stdlib.h>"
- ANSI C (C89) §3.5.2.1 — "Structure and Union Specifiers"
- ANSI C (C89) §4.7.1.1 — "The signal Function"
