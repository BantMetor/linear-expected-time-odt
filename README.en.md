# The moving-finger Chtholly list

**[English paper](paper-en.pdf) · [中文论文](paper.pdf) · [中文 README](README.md) · [CF896C](https://codeforces.com/problemset/problem/896/C)**

Keep one iterator at the run containing the previous right endpoint. Start the next search there. With independent draws from any common fixed distribution and an independent assignment probability bounded below by a positive constant, the list takes **Θ(n+m) expected structural time and O(n) space**.

| Preprint | PDF | Typst source |
|---|---|---|
| A Linear Expected-Time Bound for the Moving-Finger Chtholly List | [English · 6 pages](paper-en.pdf) | [paper-en.typ](paper-en.typ) |
| 移动指针珂朵莉链的线性期望时间分析 | [中文 · 6 页](paper.pdf) | [paper.typ](paper.typ) |

## The main result

CF896C asks for range additions, assignments, order statistics and modular power sums. Each implementation partitions the array into constant runs. The table takes m=n, independent uniform draws, independent assignments with fixed positive probability, linear construction, linear weighted selection and a fixed exponent bound.

| Implementation | Where the search begins | Expected total |
|---|---|---:|
| Ordered set | Predecessor by run start | O(n log log n) |
| Head scan | First run | Θ(n log n) |
| **[Moving finger](solve.cpp)** | **Run containing the previous right endpoint** | **Θ(n)** |

A boundary near an edge can survive many operations. A head scan keeps paying to cross it. The moving finger pays only when it changes sides. Sections 3 and 4 count these changes over the lifetime of each boundary.

![Mean boundaries crossed while locating the left endpoint](crossings.svg)

[Experiment](experiment.cpp) · [Data](scaling.csv) · 64 trials per size. The plot excludes the shared scan inside each interval.

## Extension to correlated endpoints

Sections 5 and 6 consider a different distribution. With probability 1/n an operation covers the whole array. Otherwise it covers a uniform singleton. For m=n and independent uniform operation types, the list takes Θ(n²) expected structural time and the [splay tree](splay.cpp) takes Θ(n log n). Under the independent uniform endpoint model both take linear expected time.

[Comparison code](compare.cpp) · [Results](comparison.csv) · [Reproduction guide](REPRODUCE.md)

## Quick start

~~~sh
g++ -std=c++17 -O2 solve.cpp -o solve
echo 10 10 7 9 | ./solve
~~~

The first sample prints 2, 1, 0 and 3 on separate lines. Use `./solve.exe` on Windows.

> **Scope**　This public preprint has not been peer reviewed. The deterministic contest generator does not imply the independence assumptions. No linear bound for every seed or online judge verdict is claimed. With a growing exponent bound V, the main algorithm takes O((n+m) log(1+V)) expected time including modular exponentiation.
