#include <cstdint>
#include <iostream>

#if 1 /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */
int64_t Factorial(int64_t n) { return n == 1 ? 1 : n * Factorial(n - 1); }
// If user calls the function Factorial(5):
// #5 | Factorial(1) |
// #4 | Factorial(2) |
// #3 | Factorial(3) |
// #2 | Factorial(4) |
// #1 | Factorial(5) |
// ---+--------------+
//    |   <STACK>    |
#endif /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */

#if 1 /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */
int64_t FactorialTail(int64_t n, int64_t acc = 1) {
  return n == 1 ? acc : FactorialTail(n - 1, acc * n);
}
// If user calls the function FactorialTail(5):
// #1 | FactorialTail(5, 1)   |
// ---+-----------------------+
//    |      <STACK>          |
//              ↓
// #1 | FactorialTail(4, 5)   |
// ---+-----------------------+
//    |      <STACK>          |
//              ↓
//             ...
//              ↓
// #1 | FactorialTail(1, 120) |
// ---+-----------------------+
//    |      <STACK>          |
#endif /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */

#if 1 /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */
int64_t memo[50 + 1] = {0};  // 0 means "not computed yet"
int64_t memo_calls = 0;

int64_t FibMemo(int n) {
  ++memo_calls;  // count calls for comparison
  if (n <= 1) return n;
  if (memo[n] != 0) return memo[n];  // reuse the stored result
  memo[n] = FibMemo(n - 1) + FibMemo(n - 2);
  return memo[n];
}
#endif /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */

int64_t fib_calls = 0;

int64_t Fib(int n) {
  ++fib_calls;  // count calls for comparison
  return n <= 1 ? n : Fib(n - 1) + Fib(n - 2);
}

int main() {
  std::cout << "Factorial(20): " << Factorial(20) << std::endl;
  std::cout << "FactorialTail(20): " << FactorialTail(20) << std::endl;

#if 1 /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */
  int64_t plain = Fib(30);    // calls are counted before printing
  int64_t memoed = FibMemo(30);
  std::cout << "Fib(30): " << plain << ", calls: " << fib_calls << std::endl;
  std::cout << "FibMemo(30): " << memoed << ", calls: " << memo_calls
            << std::endl;
#endif /* DO NOT CONTAIN THIS LINE IN THE MARKDOWN */
  return 0;
}
