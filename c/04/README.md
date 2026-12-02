<!-- _class: lead -->

# 컴퓨터프로그래밍기초

## Functions and Program Structure

### [munseong.jeong@daejin.ac.kr](mailto:munseong.jeong@daejin.ac.kr)

---

## Basics of Functions

- 프로그램 전체를 `main` 함수 하나에 작성하기보다 **작업 단위별로 여러 함수로 나누는 것을 권장**

### 함수 사용 이점

1. 응집도 증가와 결합도 감소
   - 응집도(cohesion): 한 함수의 코드가 하나의 작업에 집중된 정도
   - 결합도(coupling): 함수 사이의 의존 정도
   - **함수마다 지역 변수를 따로 가지므로 함수 사이의 불필요한 상호작용이 줄어듦**
2. 재사용성
   - 같은 작업이 필요하면 함수를 호출하기만 하면 됨
3. 가독성 향상
   - `main`은 작업의 흐름만 담고 세부 구현은 각 함수가 담당
4. 유지보수성 향상
   - 수정이 필요할 때 **해당 함수만 고치면 됨**

---

## Basics of Functions (Cont'd - 1)

- 입력된 줄 중 특정 패턴이 포함된 줄만 출력하는 프로그램
  - UNIX 유틸리티 `grep`의 축소판
  - 세 함수(`getline`, `strindex`, `printf`)로 구성
    - `printf`는 표준 함수, `getline`, `strindex`는 사용자 정의 함수
  - e.g., 패턴이 `"ould"`일 때의 입력과 출력

```text
while (there's another line)           → getline
    if (the line contains the pattern) → strindex
        print it                       → printf
```

![h:300 center](img/00-grep.png)

---

## Basics of Functions (Cont'd - 2)

[//]: # "INCLUDE: ./c/04/src/00_grep.c --to 8"

---

## Basics of Functions (Cont'd - 3)

[//]: # "INCLUDE: ./c/04/src/00_grep.c --from 10 --to 24"

---

## Basics of Functions (Cont'd - 4)

[//]: # "INCLUDE: ./c/04/src/00_grep.c --from 26 --to 38"

---

## Basics of Functions (Cont'd - 5)

[//]: # "INCLUDE: ./c/04/src/00_grep.c --from 40"

---

## Basics of Functions (Cont'd - 6)

### 함수 정의

```text
return-type function-name(parameter-list)
{
    declarations
    statements
}
```

- C89에서 반환 타입을 생략하면 `int`로 간주함(C99부터 생략 불가)
- 매개변수가 없는 함수는 `(void)`로 명시
  - C89에서 `()`는 "매개변수 정보 없음"을 뜻하며 전달인자 검사가 이루어지지 않음
- 값을 반환하지 않는 함수의 반환 타입은 `void`

---

## Basics of Functions (Cont'd - 7)

### 함수 간 통신 방법

| Category                   | Description                                                               |
| -------------------------- | ------------------------------------------------------------------------- |
| Argument / Parameter       | Value is copied and passed to the **callee**                              |
| Return Value               | Computation result is copied back to the **caller**                       |
| External (Global) Variable | Shared access without copying; **beware of tight coupling when overused** |

---

## Basics of Functions (Cont'd - 8)

### 값 반환

```text
jump-statement:
    goto identifier ;
    continue ;
    break ;
    return expression(opt) ; ←
```

- `return` 문은 함수를 끝내고 표현식의 값을 호출한 쪽으로 돌려줌
- 반환 타입이 `void`인 함수는 값 없이 `return;`만 사용

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 4 --to 7 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 13 --to 13 --no-comment"

---

## Basics of Functions (Cont'd - 9)

- `return` 표현식의 타입과 함수의 반환 타입이 다르면, 값은 **함수의 반환 타입**으로 변환됨(대입과 같은 규칙)

[//]: # "INCLUDE: ./c/04/src/01_return_type.c"

---

## Basics of Functions (Cont'd - 10)

### 다중 소스 파일 구성

- 앞의 `grep` 프로그램을 함수별 소스 파일로 나눈 구성

```text
.
|-- getline.c
|-- main.c
`-- strindex.c
```

[//]: # "INCLUDE: ./c/04/src/grep/Makefile --reference"

---

## Basics of Functions (Cont'd - 11)

- `getline.c`

[//]: # "INCLUDE: ./c/04/src/grep/getline.c"

---

## Basics of Functions (Cont'd - 12)

- `main.c`

[//]: # "INCLUDE: ./c/04/src/grep/main.c --to 8"

---

## Basics of Functions (Cont'd - 13)

[//]: # "INCLUDE: ./c/04/src/grep/main.c --from 10"

---

## Basics of Functions (Cont'd - 14)

- `strindex.c`

[//]: # "INCLUDE: ./c/04/src/grep/strindex.c"

---

## Basics of Functions (Cont'd - 15)

### 빌드 방법

```bash
# Before building, make sure you are in the directory that contains all your
# source files:
cd path/to/your/source_directory

# Step-by-step build
gcc -c main.c getline.c strindex.c -ansi -Wall
gcc main.o getline.o strindex.o -o $(basename $PWD) -ansi -Wall

# One-line version
gcc *.c -o $(basename $PWD) -ansi -Wall
```

---

## Functions Returning Non-integers

- 숫자 문자열을 `double` 값으로 변환하는 `atof` 함수(반환 타입이 `int`가 아닌 함수)

[//]: # "INCLUDE: ./c/04/src/02_atof.c"

---

## Functions Returning Non-integers (Cont'd - 1)

- 한 줄에 수 하나씩 입력받아 누적 합을 출력하는 계산기
  - `main.c`는 `stdlib.h`를 포함해 `atof`의 선언(`double` 반환)을 얻음

```text
.
|-- getline.c  # NB: Reuse previously implemented file
`-- main.c
```

[//]: # "INCLUDE: ./c/04/src/rudimentary_calc/Makefile --reference"
[//]: # "INCLUDE: ./c/04/src/rudimentary_calc/getline.c --reference"

---

## Functions Returning Non-integers (Cont'd - 2)

- `main.c`

[//]: # "INCLUDE: ./c/04/src/rudimentary_calc/main.c"

---

## Functions Returning Non-integers (Cont'd - 3)

### 다중 소스 파일 컴파일 시 주의사항

- 다중 소스 파일 빌드 과정

```text
1. Compile each source file into an object file
   (Source file → Preprocessing → Compiling → Assembling → Object file)

2. Link the resulting object files together with system libraries
   (Object files + system libraries → Linking → Single executable file)
```

- 아래처럼 함수 선언을 빠뜨리면 문제가 발생함

```text
.
|-- func.c # Included functions' implementations
`-- main.c # Declarations of the functions implemented in func.c are missing
```

- C89 컴파일러는 선언 없이 호출된 함수를 **`int`를 반환하는 함수로 암묵적으로 선언**하므로 컴파일 오류가 발생하지 않음
  - C99부터는 암묵적 함수 선언이 허용되지 않음
- 링커는 이름만으로 호출부와 정의를 연결하므로 반환 타입 불일치를 검사하지 않음
- 결과: `double`을 반환하는 `bar`의 반환값을 `int`로 해석함(미정의 동작)

---

## Functions Returning Non-integers (Cont'd - 4)

- `func.c`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 20 --to 28 --no-comment"

- `main.c`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 34 --to 36 --no-comment"

---

## External Variables

### 내부 (Internal)와 외부 (External)

- 내부는 **함수의 본문** 또는 **복합문**을 의미하며, 변수(지역 변수와 매개변수), 함수의 선언, 문장 사용 가능
  - **문장은 내부에만 존재할 수 있음**
- 외부는 **함수 외부**를 의미하며, 변수(외부 변수), 함수의 선언, 함수의 정의 사용 가능
  - **함수 정의는 외부에만 존재할 수 있음**

### 내부 변수와 외부 변수의 차이

- 내부 변수는 선언한 블록 안에서만 사용 가능하나, 외부 변수는 여러 함수에서 사용 가능
- 내부 변수의 수명(lifetime)은 블록 실행 기간이나, 외부 변수의 수명은 프로그램 실행 기간
- 초기화를 생략하면 자동 내부 변수는 불확정 값을, 외부 변수는 `0`을 가짐

---

## External Variables (Cont'd - 1)

### 외부 변수 사용 시 주의사항

- 외부 변수를 많은 함수가 함께 사용하면 **함수 사이의 의존 관계**가 늘어 모듈성이 떨어짐
- 이름이 짧으면 같은 이름의 지역 변수가 외부 변수를 가릴(shadowing) 위험이 있음

[//]: # "INCLUDE: ./c/04/src/03_shadow_external.c"

---

## External Variables (Cont'd - 2)

- 후위 표기법(postfix notation, RPN: Reverse Polish Notation)과 스택(stack)을 사용하는 외부 변수 기반 계산기 프로그램
  - Infix notation: 연산자가 피연산자 사이에 위치하는 표기법
    - 사람은 사칙연산을 표현할 때 infix 표기를 사용
    - e.g., `(1 - 2) * (4 + 5)`
  - Postfix notation: 연산자가 피연산자 뒤에 위치하는 표기법
    - **괄호 없이도 계산 순서가 정해지며, 스택으로 간단히 계산할 수 있음**
    - e.g., `1 2 - 4 5 + *`
  - 스택(Stack)
    - 한쪽 방향에서만 데이터를 추가(push)하거나 제거(pop)할 수 있는 구조

![h:250 center](img/01-stack.png)

---

## External Variables (Cont'd - 3)

- 스택을 사용한 postfix notation 수식 처리 과정:
  1. 수식의 피연산자를 스택에 push
  2. 수식의 연산자를 만나면 두 데이터를 pop하여 연산한 뒤 결과를 스택에 push
  - e.g., `1 2 - 4 5 + *`

| Token | `1`     | `2`     | `-`      | `4`     | `5`     | `+`     | `*`      |
| ----- | ------- | ------- | -------- | ------- | ------- | ------- | -------- |
| 0     | **`1`** | `1`     | **`-1`** | `-1`    | `-1`    | `-1`    | **`-9`** |
| 1     |         | **`2`** |          | **`4`** | `4`     | **`9`** |          |
| 2     |         |         |          |         | **`5`** |         |          |

---

## External Variables (Cont'd - 4)

- 외부 변수 기반 계산기 프로그램 구조

```text
while (next operator or operand is not end-of-file indicator)
    if (number)
        push it
    else if (operator)
        pop operands
        do operation
        push result
    else if (newline)
        pop and print top of stack
    else
        error
```

---

## External Variables (Cont'd - 5)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --to 22"

---

## External Variables (Cont'd - 6)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --from 23 --to 39"

- **뺄셈과 나눗셈은 교환법칙이 성립하지 않으므로 피연산자 순서가 중요함**
- `pop() - pop()`에서 두 `pop` 호출의 평가 순서는 미지정(unspecified)이므로 먼저 `op2`에 꺼내 순서를 고정함
- 나눗셈의 제수는 `0`이 아니어야 함

---

## External Variables (Cont'd - 7)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --from 40 --to 55"

- 외부 변수의 이름은 선언된 지점부터 파일의 끝까지 유효(파일 스코프, Scope Rules에서 설명)
- 외부 변수 `sp`, `val`은 `main`이 이름으로 접근하지 못하도록 **의도적으로** `main` 뒤에 선언함

---

## External Variables (Cont'd - 8)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --from 57 --to 76"

- `#include`로 포함한 헤더 파일의 선언은 포함한 지점부터 그 소스 파일의 끝까지 유효

---

## External Variables (Cont'd - 9)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --from 78 --to 99"

---

## External Variables (Cont'd - 10)

[//]: # "INCLUDE: ./c/04/src/04_stack_calc.c --from 101"

- `#define`으로 정의한 매크로는 정의한 지점부터 그 소스 파일의 끝까지 유효
- 숫자의 끝을 알려면 숫자가 아닌 문자를 하나 더 읽어야 하므로, 읽은 문자를 되돌려 놓을 곳이 필요
  - `ungetch`: 아직 처리하지 않은 문자를 버퍼 `buf`에 되돌려 놓음
  - `getch`: `buf`에 문자가 있으면 그것을 먼저 반환하고, 없으면 `getchar`로 읽음

---

## Scope Rules

### ANSI C (C89) §3.1.2.1 — "Scopes of Identifiers"

> An identifier is visible (i.e., can be used) only within a region of program text called its scope. There are four kinds of scopes: function, file, block, and function prototype.

- 스코프(scope): 식별자(identifier)를 사용할 수 있는 프로그램 텍스트의 영역

| Scope Type          | Applicable Identifiers        | Start Point                | End Point                   | Summary Description                     |
| ------------------- | ----------------------------- | -------------------------- | --------------------------- | --------------------------------------- |
| **File Scope**      | Global variables, functions   | Point of declaration       | End of the translation unit | Visible throughout the file             |
| **Block Scope**     | Local variables, parameters   | Point of declaration       | End of the enclosing block  | Visible only within the block           |
| **Function Scope**  | Labels (for `goto`)           | Beginning of the function  | End of the function         | Labels are visible anywhere in function |
| **Prototype Scope** | Parameter names in prototypes | Beginning of the prototype | End of the prototype        | Names are valid only in the prototype   |

- 번역 단위(translation unit): 소스 파일 하나와 그 파일이 `#include`로 포함한 내용을 전처리한 결과(컴파일 단위)

---

## Scope Rules (Cont'd - 1)

### 파일 스코프 (File Scope)

- 식별자(변수 또는 함수의 이름)를 모든 블록의 바깥(outside of all blocks)에서 선언한 경우
- 선언된 위치부터 번역 단위의 끝까지 유효

[//]: # "INCLUDE: ./c/04/src/05_file_scope.c"

---

## Scope Rules (Cont'd - 2)

### 블록 스코프 (Block Scope)

- 식별자를 블록 안(또는 함수 정의의 매개변수 목록)에서 선언한 경우
- 선언된 위치부터 그 블록의 끝까지 유효
- 안쪽 블록에서 같은 이름을 선언하면 바깥 식별자가 가려짐(shadowing)

[//]: # "INCLUDE: ./c/04/src/06_block_scope.c"

---

## Scope Rules (Cont'd - 3)

### 함수 스코프 (Function Scope)

- 레이블(label)만 갖는 스코프로, 레이블은 그 함수 전체에서 유효(앞에 있는 `goto`에서도 사용 가능)

[//]: # "INCLUDE: ./c/04/src/07_function_scope.c"

---

## Scope Rules (Cont'd - 4)

### 프로토타입 스코프 (Prototype Scope)

- 함수 선언(원형)의 매개변수 이름이 갖는 스코프
- 매개변수 이름은 그 선언 안에서만 유효함
- **이름은 문서화 용도이며, 컴파일러는 매개변수의 개수와 타입만 사용**

[//]: # "INCLUDE: ./c/04/src/08_prototype_scope.c"

---

## Scope Rules (Cont'd - 5)

### ANSI C (C89) §3.5.1 — "Storage-Class Specifiers"

```text
storage-class-specifier: typedef  extern  static  auto  register
```

- 연결성(linkage): 같은 이름의 선언들이 같은 대상을 가리키는지 정하는 성질
  - 외부 연결(external): 다른 번역 단위의 같은 이름과 연결됨
  - 내부 연결(internal): 같은 번역 단위 안에서만 연결됨
- 저장 기간(storage duration): 객체(object)가 메모리에 존재하는 기간

---

## Scope Rules (Cont'd - 6)

- 저장 클래스 지정자별 스코프·연결성·저장 기간

| Keyword    | Scope        | Linkage         | Storage Duration                 | Description                                     |
| ---------- | ------------ | --------------- | -------------------------------- | ----------------------------------------------- |
| `auto`     | Block        | None            | Automatic (expires at block end) | Default for local variables                     |
| `register` | Block        | None            | Automatic                        | Cannot take address, register optimization hint |
| `static`   | Block / File | None / Internal | Static (until program ends)      | Retains value / Not accessible from other files |
| `extern`   | Block / File | External        | Static                           | References a definition from another file       |
| `typedef`  | Block / File | None            | None (type alias only)           | Defines a new type name (alias) **only**        |

---

## Scope Rules (Cont'd - 7)

### Storage Class Specifiers — `auto`

```text
Scope            : Block Scope
Linkage          : No Linkage
Storage Duration : Automatic
```

- 함수 바깥(파일 스코프)에서 사용 불가(block scope, no linkage)
- 블록에 진입할 때 생성되고 블록을 벗어나면 소멸(automatic)
- 지역 변수는 지정하지 않아도 `auto` 저장 클래스이므로 키워드를 거의 쓰지 않음

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 46 --to 46 --no-comment"

---

## Scope Rules (Cont'd - 8)

### Storage Class Specifiers — `register`

```text
Scope            : Block Scope
Linkage          : No Linkage
Storage Duration : Automatic
```

- 함수 바깥(파일 스코프)에서 사용 불가(block scope, no linkage)
- 블록에 진입할 때 생성되고 블록을 벗어나면 소멸(automatic)
- 변수를 CPU 레지스터에 두라고 컴파일러에 **제안**하는 키워드
  - 컴파일러는 제안을 무시할 수 있음
- `register`로 선언한 객체에는 실제 저장 위치와 관계없이 주소 연산자(`&`)를 사용할 수 없음
- 현대 컴파일러는 최적화 과정에서 레지스터 배치를 스스로 결정하므로 거의 쓰지 않음

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 55 --to 56 --no-comment"

---

## Scope Rules (Cont'd - 9)

### Storage Class Specifiers — `static`

```text
Scope            : Block Scope / File Scope
Linkage          : No Linkage  / Internal Linkage
Storage Duration : Static      / Static
```

- 블록 안(block scope, no linkage)과 함수 바깥(file scope, internal linkage) 모두 사용 가능
- 프로그램 시작 시 생성되어 프로그램 종료 시 소멸(static)
  - 블록 스코프 `static` 변수는 함수 호출이 끝나도 값이 유지됨
  - 파일 스코프 `static` 변수·함수는 다른 번역 단위에서 이름으로 접근할 수 없음
- 초기화자가 없으면 `0`으로 초기화되며, 초기화는 프로그램 시작 전 한 번만 일어남

---

## Scope Rules (Cont'd - 10)

### Block-Scope `static`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 63 --to 68 --no-comment"

### File-Scope `static`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 72 --to 78 --no-comment"

---

## Scope Rules (Cont'd - 11)

### Storage Class Specifiers — `extern`

```text
Scope            : Block Scope      / File Scope
Linkage          : External Linkage / External Linkage
Storage Duration : Static           / Static
```

- 블록 안(block scope)과 함수 바깥(file scope) 모두 사용 가능
- 가리키는 객체는 프로그램 시작 시 생성되어 프로그램 종료 시 소멸(static)
- 다른 번역 단위에 정의된 외부 변수·함수를 사용할 수 있게 하는 선언(external linkage)
  - `static`이 붙지 않은 외부 변수·함수만 참조 가능
- 같은 파일 앞쪽에 정의된 외부 변수를 함수 안에서 사용할 때 `extern` 선언은 생략 가능
  - 외부 변수는 파일 스코프를 가지며, `static`이 없으면 외부 연결을 가짐
- 초기화자가 있는 정의가 한 번역 단위에 두 번 이상 있으면 컴파일 오류 발생

---

## Scope Rules (Cont'd - 12)

### Block-Scope `extern`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 82 --to 91 --no-comment"

### File-Scope `extern`

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 95 --to 98 --no-comment"

---

## Scope Rules (Cont'd - 13)

### 외부 선언 (External Declarations)과 외부 정의 (External Definitions)

- 선언(declaration): 식별자의 이름과 타입을 알림
- 정의(definition): 선언 중 객체의 저장 공간을 할당하거나 함수의 본문을 제공하는 것
- 함수 바깥에서 `extern` 없이 쓴 변수 선언은 **정의**(초기화자가 없으면 잠정적 정의, tentative definition)
- 함수 바깥에서 `extern`을 붙인 변수 선언은 **선언만 수행**
  - 저장 공간을 할당하지 않고 정의가 다른 곳에 있음을 알림
- **함수 선언은 `extern`을 생략해도 외부 연결을 가지므로** `extern` 키워드는 선택사항

---

## Scope Rules (Cont'd - 14)

### 외부 변수 정의

- 식별자의 **저장 공간을 할당**
- 외부 연결을 갖는 변수는 프로그램 전체에서 한 번만 정의해야 함
  - 여러 파일에 같은 이름을 정의하면 링크 오류 발생(e.g., GCC 10 이상 기본 설정)

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 102 --to 104 --no-comment"

---

## Scope Rules (Cont'd - 15)

### 외부 변수 선언

- 다른 파일에 정의된 외부 배열을 선언할 때는 크기를 생략할 수 있음
  - 이 경우 `sizeof`로 배열 크기를 구할 수 없으므로 크기를 별도로 전달

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 110 --to 115 --no-comment"

---

## Scope Rules (Cont'd - 16)

### Memory Hierarchy

![h:480 center](img/02-memory-hierarchy.png)

---

## Scope Rules (Cont'd - 17)

### Memory Layout

![h:220 center](img/03-memory-layout.png)

- 일반적인 리눅스 프로세스의 메모리 배치(C 표준이 정한 것은 아님)
- Stack: 자동 변수, 함수 호출마다 생성되는 스택 프레임
- Heap: 실행 중 동적으로 할당한 메모리(6장의 `malloc`)
- .bss: 초기화자가 없거나 `0`으로 초기화한 정적 저장 기간 객체(외부 변수, `static` 변수)
- .data: `0`이 아닌 값으로 초기화한 정적 저장 기간 객체
- .rodata: 문자열 리터럴 등 읽기 전용 데이터
- .text: 함수의 기계어 코드

---

## Header Files

- 헤더 파일: 여러 소스 파일이 공유할 함수 선언, 외부 변수 선언, 매크로 정의 등을 모은 파일(확장자 `.h`)
  - 공유하는 선언을 한 곳에 두므로 파일마다 선언이 어긋나는 것을 방지

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 119 --to 121 --no-comment"

- 사용자 정의 헤더 파일은 상대 경로 또는 절대 경로로 포함할 수 있음
  - 상대 경로: `#include`를 작성한 소스 파일의 위치가 기준
  - 절대 경로: 파일 시스템의 루트부터 적은 전체 경로

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 125 --to 129 --no-comment"

---

## Header Files (Cont'd - 1)

### `#include "..."` vs `#include <...>`

- 탐색 경로는 구현 정의이며, 아래는 GCC의 탐색 순서
- `#include "..."`: 사용자 정의 헤더 파일을 포함할 때 사용
  1. `#include`를 작성한 소스 파일의 디렉터리
  2. `-I` 옵션으로 지정한 경로
  3. 표준 포함 경로(e.g., `/usr/include`)
  4. 끝내 찾지 못하면 전처리 단계에서 오류 발생
- `#include <...>`: 표준 라이브러리 헤더 파일을 포함할 때 사용
  1. `-I` 옵션으로 지정한 경로
  2. 표준 포함 경로
  3. 끝내 찾지 못하면 전처리 단계에서 오류 발생(소스 파일의 디렉터리는 탐색하지 않음)

---

## Header Files (Cont'd - 2)

### `gcc -I`

- 헤더 파일 탐색 경로를 추가하는 옵션
- `./` 경로에서 컴파일할 때, `-I./include` 옵션을 같이 전달하면 `my_math.h` 헤더 파일을 올바르게 참조할 수 있음

```text
.
|-- include
|   `-- my_math.h
`-- src
    `-- my_math.c
```

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 133 --to 139 --no-comment"

```bash
gcc src/my_math.c -o my_math -I./include
```

---

## Header Files (Cont'd - 3)

### `gcc -E -P`

- 전처리 결과를 확인하는 옵션
  - `-E`: 전처리만 수행하고 컴파일하지 않음
  - `-P`: 전처리 결과에서 줄 번호 표시(line marker)를 제거
- 결과 파일(`.i`)이 곧 **번역 단위**
  - `#include`는 헤더 내용으로, `PI`는 `3.14159`로 치환되어 있음

```bash
gcc src/my_math.c -o my_math.i -I./include -E -P
```

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 143 --to 148 --no-comment"

---

## Header Files (Cont'd - 4)

### 헤더 가드 (Header Guard)

- 아래 `child.c`는 `grandparent.h`를 직접 한 번, `parent.h`를 통해 한 번 **중복 포함**하므로 `func` 재정의 오류 발생

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 152 --to 156 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 160 --to 161 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 165 --to 167 --no-comment"

---

## Header Files (Cont'd - 5)

- 헤더 가드: 한 번역 단위에 같은 헤더가 **두 번 이상 포함되어도 내용이 한 번만 들어가게** 하는 장치
  - 처음 포함될 때 매크로(`GRANDPARENT_H`)를 정의하고, 이후에는 `#ifndef` 조건이 거짓이 되어 내용을 건너뜀

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 171 --to 178 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 160 --to 161 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 165 --to 167 --no-comment"

---

## Header Files (Cont'd - 6)

- 헤더 파일을 사용해 여러 파일로 나눈 외부 변수 기반 계산기
  - `calc.h`가 파일 사이에서 공유할 선언을 모아 둠
  - `sp`, `val`, `buf`, `bufp`는 각 파일에만 두어 다른 파일에서 접근하지 않게 함

```text
.
├── calc.h
├── getch.c
├── getop.c
├── main.c
└── stack.c
```

[//]: # "INCLUDE: ./c/04/src/calc/Makefile --reference"

---

## Header Files (Cont'd - 7)

- `calc.h`

[//]: # "INCLUDE: ./c/04/src/calc/calc.h"

---

## Header Files (Cont'd - 8)

- `getch.c`

[//]: # "INCLUDE: ./c/04/src/calc/getch.c"

---

## Header Files (Cont'd - 9)

- `stack.c`

[//]: # "INCLUDE: ./c/04/src/calc/stack.c --to 15"

---

## Header Files (Cont'd - 10)

[//]: # "INCLUDE: ./c/04/src/calc/stack.c --from 17"

---

## Header Files (Cont'd - 11)

- `getop.c`

[//]: # "INCLUDE: ./c/04/src/calc/getop.c --to 14"

---

## Header Files (Cont'd - 12)

[//]: # "INCLUDE: ./c/04/src/calc/getop.c --from 15"

---

## Header Files (Cont'd - 13)

- `main.c`

[//]: # "INCLUDE: ./c/04/src/calc/main.c --to 19"

---

## Header Files (Cont'd - 14)

[//]: # "INCLUDE: ./c/04/src/calc/main.c --from 20 --to 36"

---

## Header Files (Cont'd - 15)

[//]: # "INCLUDE: ./c/04/src/calc/main.c --from 37"

---

## Recursion

- 재귀(recursion): 함수가 직접 또는 다른 함수를 거쳐 자기 자신을 호출하는 것
  - 문제를 같은 형태의 더 작은 문제로 나누어 해결

![center](img/04-recursion.png)

---

## Recursion (Cont'd - 1)

- 정수를 10진수로 출력하는 `printd` 함수
  - 앞자리(`n / 10`)를 재귀 호출로 먼저 출력한 뒤 마지막 자리(`n % 10`)를 출력

[//]: # "INCLUDE: ./c/04/src/09_printd.c"

---

## Recursion (Cont'd - 2)

### 스택 프레임 (Stack Frame)

- 함수가 호출될 때마다 스택 영역에 스택 프레임(stack frame)이 생성되고, 함수가 반환되면 제거됨
- 아래는 개념도이며, 실제 배치는 CPU와 호출 규약(ABI)에 따라 다름(e.g., x86-64는 앞쪽 전달인자를 레지스터로 전달)

```text
+-----------------------------------------+
| Parameters (opt), Local variables (opt) |
| return address                          |
| previous frame ptr                      |
+-----------------------------------------+
```

---

## Recursion (Cont'd - 3)

- `printd` 함수는 아래와 같이 스택 프레임이 생성됨

```text
Stack (High Address)
+-------------------+
|                   | <-- main() (no parameters or local variables)
| return address    | <-- to C runtime (OS)
| prev frame ptr    | <-- C runtime's frame ptr
+-------------------+
| n = 123           | <-- printd(123)
| return address    | <-- an address of the next op, return 0;
| prev frame ptr    | <-- main()'s frame ptr
+-------------------+
| n = 12            | <-- printd(12)
| return address    | <-- an address of the next op, putchar(123 % 10 + '0');
| prev frame ptr    | <-- printd(123)'s frame ptr
+-------------------+
| n = 1             | <-- printd(1), top of the stack
| return address    | <-- an address of the next op, putchar(12 % 10 + '0');
| prev frame ptr    | <-- printd(12)'s frame ptr
+-------------------+
Stack (Low Address)
```

---

## Recursion (Cont'd - 4)

### `printd` 함수의 호출 흐름 시각화

![center](img/05-printd.png)

- 장점: 트리 탐색, 분할 정복처럼 스스로를 닮은 문제를 간결하게 표현
- 단점: 호출마다 스택 프레임이 생기므로 재귀 깊이에 비례해 스택을 사용하며, 호출 비용이 반복문보다 큼

---

## Recursion (Cont'd - 5)

- 퀵 정렬(quicksort)을 재귀로 구현한 `qsort` 함수
  - 기준 원소(pivot)보다 작은 원소와 큰 원소로 나눈 뒤, 두 부분을 각각 재귀 호출로 정렬

[//]: # "INCLUDE: ./c/04/src/10_qsort.c --to 18"

---

## Recursion (Cont'd - 6)

[//]: # "INCLUDE: ./c/04/src/10_qsort.c --from 20"

- 배열 `16, 4, 12, 9, 13, 15, 1, 8, 11` 오름차순 정렬 과정

![center](img/06-qsort.png)

---

## The C Preprocessor

- 전처리기: 컴파일 전에 `#`으로 시작하는 전처리 지시문(preprocessing directive)을 처리하는 단계

### 파일 포함 (File Inclusion)

```text
#include <filename>
#include "filename"
#include token-sequence
```

- 지시문 위치에 대상 파일의 내용을 그대로 삽입
- 사용자 정의 헤더 파일은 `"filename"`, 표준 라이브러리 헤더 파일은 `<filename>`
- 매크로로 정의한 토큰(token-sequence)도 사용 가능(치환 결과가 위 두 형태여야 함)

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 182 --to 187 --no-comment"

---

## The C Preprocessor (Cont'd - 1)

### 매크로 치환 (Macro Substitution)

```text
#define identifier token-sequence
#define identifier(identifier, ... , identifier) token-sequence
#undef identifier
```

- 이후 소스 코드에 나타나는 식별자(identifier)를 토큰(token-sequence)으로 치환
- 식별자는 변수명 규칙을 따르며 **대문자로 작성하는 것이 관례**
- 정의한 위치부터 파일의 끝 또는 `#undef`로 해제한 위치까지 유효

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 191 --to 193 --no-comment"

---

## The C Preprocessor (Cont'd - 2)

- 문자열 상수 안의 이름은 토큰이 아니므로 **치환되지 않음**
- 이름의 일부만 같은 식별자(`TOKENIZER`)도 치환되지 않음

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 197 --to 197 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 205 --to 207 --no-comment"

---

## The C Preprocessor (Cont'd - 3)

### 매크로 치환의 다양한 형태 1 - 함수형 매크로 (Function-Like Macro Definition)

[//]: # "INCLUDE: ./c/04/src/11_macro_func.c"

- 매개변수를 받아 치환하는 매크로
- 호출 위치에 코드가 직접 펼쳐지므로 함수 호출 비용이 없음
- **전처리기는 텍스트만 치환하므로 전달인자의 타입을 검사하지 않음**
  - 매크로 본문의 매개변수와 전체 표현식은 괄호로 감싸야 함

---

## The C Preprocessor (Cont'd - 4)

### 함수형 매크로 사용 시 주의사항

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 212 --to 213 --no-comment"

- 부수 효과가 있는 전달인자는 여러 번 평가될 수 있음

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 219 --to 221 --no-comment"

- 매개변수를 괄호로 감싸지 않으면 연산자 우선순위 때문에 의도와 다르게 계산됨

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 225 --to 226 --no-comment"

---

## The C Preprocessor (Cont'd - 5)

### 매크로 치환의 다양한 형태 2 - 여러 줄 매크로 (Multi-Line Macro)

- 치환할 내용이 여러 줄이면 각 줄 끝에 백슬래시(`\`)를 붙임
  - 전처리기는 줄 끝의 `\`와 줄바꿈을 지워 한 줄로 이어 붙임

[//]: # "INCLUDE: ./c/04/src/12_macro1.c"

---

## The C Preprocessor (Cont'd - 6)

### 여러 줄 매크로 (Multi-Line Macro) 사용 시 권장 형태

- 여러 문장으로 된 매크로는 **`do { ... } while (0)`으로 감싸는 것이 관례**
  - 매크로 호출이 세미콜론과 함께 문장 하나로 동작함
- 감싸지 않으면 `if (flag) GREETING_MESSAGE;`에서 첫 번째 `printf`만 `if`에 속함

[//]: # "INCLUDE: ./c/04/src/13_macro2.c"

---

## The C Preprocessor (Cont'd - 7)

### 매크로 치환의 다양한 형태 3 - 함수형 매크로의 문자열 전달 방법

- 문자열화 연산자 `#`: 매크로 본문에서 매개변수 앞에 붙이면 전달인자를 문자열 리터럴로 바꿈
  - e.g., `dprint(i)`의 `#x`는 `"i"`가 됨

[//]: # "INCLUDE: ./c/04/src/14_macro3.c"

---

## The C Preprocessor (Cont'd - 8)

- 치환 결과의 이웃한 문자열 상수는 컴파일 과정에서 하나의 문자열로 연결됨

[//]: # "INCLUDE: ./c/04/src/14_macro3.c --from 4 --to 4 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 233 --to 238 --no-comment"

---

## The C Preprocessor (Cont'd - 9)

### 매크로 치환의 다양한 형태 4 - 토큰 연결 연산자 (Token-Pasting Operator)

- 토큰 연결 연산자 `##`: 양쪽 토큰을 하나의 토큰으로 이어 붙이는 전처리 연산자
- 아래 예에서 `begin`은 `DECODE(a, n, i, m, a, t, e)` → `m##a##i##n` → `main`으로 치환됨

[//]: # "INCLUDE: ./c/04/src/15_token_pasting_operator1.c"

---

## The C Preprocessor (Cont'd - 10)

### 토큰 연결 연산자를 사용한 디버깅 함수형 매크로

- `DEBUG(age, INT)`는 `DEBUG_INT(age)`로 치환된 뒤 다시 `printf` 호출로 치환됨

[//]: # "INCLUDE: ./c/04/src/16_token_pasting_operator2.c"

---

## The C Preprocessor (Cont'd - 11)

### 조건부 포함 (Conditional Inclusion)

```text
#if constant-expression
#ifdef identifier
#ifndef identifier

#elif constant-expression

#else

#endif
```

---

## The C Preprocessor (Cont'd - 12)

- 전처리 과정에서 조건에 따라 포함할 코드를 선택하는 예
  - 정의되지 않은 식별자는 `#if`에서 `0`으로 평가되므로 비교할 값(`SYSV`, `BSD`, `MSDOS`)을 먼저 정의함

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 243 --to 258 --no-comment"

---

## The C Preprocessor (Cont'd - 13)

### 전처리 연산자 `defined`

- `defined(NAME)`: `NAME`이 매크로로 정의되어 있으면 `1`, 아니면 `0`으로 평가되는 전처리 연산자
  - `#ifdef NAME`은 `#if defined(NAME)`, `#ifndef NAME`은 `#if !defined(NAME)`과 같음

---

## The C Preprocessor (Cont'd - 14)

- `#ifdef`, `#ifndef`, `defined`를 사용하는 형태

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 262 --to 280 --no-comment"

---

## The C Preprocessor (Cont'd - 15)

### 조건부 포함의 대표적인 예 - 헤더 가드

[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 284 --to 287 --no-comment"
[//]: # "INCLUDE: ./c/04/src/_snippet.c --from 291 --to 294 --no-comment"

- 두 형태는 같은 의미
- `#if !defined(HDR)`는 부정 연산자(`!`)가 포함되어 길어짐
- 헤더 가드에는 더 간결한 `#ifndef HDR` 형태가 관례적으로 쓰임

---

## 참고 자료 (References)

- The C Programming Language, 2nd ed.(TCPL) §4 — "Functions and Program Structure"
- ANSI C (C89) §3.1.2.1 — "Scopes of Identifiers"
- ANSI C (C89) §3.5.1 — "Storage-Class Specifiers"
- **GCC Manual — Search Path**: [https://gcc.gnu.org/onlinedocs/cpp/Search-Path.html](https://gcc.gnu.org/onlinedocs/cpp/Search-Path.html)
