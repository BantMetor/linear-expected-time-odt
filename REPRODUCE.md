# Reproduction guide · 复现说明

[中文首页](README.md) · [English home](README.en.md)

## 1. Correctness · 正确性

Use GCC with C++17 and Python 3. Keep assertions enabled. Append .exe to executable paths on Windows.

~~~sh
g++ -std=c++17 -O2 solve.cpp -o solve
g++ -std=c++17 -O2 splay.cpp -o splay
python check.py ./solve
python check.py ./splay
g++ -std=c++17 -O2 -D_GLIBCXX_DEBUG test.cpp -o test
./test
g++ -std=c++17 -O2 -DUSE_SPLAY -D_GLIBCXX_DEBUG test.cpp -o verify
./verify
python large.py ./solve ./splay
~~~

| Check | Recorded outcome |
|---|---|
| [Independent generator and array oracle](check.py) | Both samples and 100 generated cases of 500 operations passed per implementation |
| [Direct operations](test.cpp) | 300,000 operations including 152,512 queries passed per implementation |
| [Cross-implementation regression](large.py) | 449,792 output lines agreed across 10 seeds at n=m=100,000 and V=10⁹ |

The direct tests also check movement counts for the list and visited runs for the tree. The large regression shares selection and exponentiation logic across implementations. The independent checks use smaller cases.

两版都通过了官方样例、小规模朴素对拍和直接操作测试。大规模对照仅验证输出一致性。测试脚本没有提交在线评测。

## 2. Structural counts · 结构计数

~~~sh
g++ -std=c++17 -O2 experiment.cpp -o experiment
./experiment
g++ -std=c++17 -O2 compare.cpp -o compare
./compare
g++ -std=c++17 -O2 -DSTATS solve.cpp -o stats
echo 100000 100000 7 1000000000 | ./stats > answers.txt
~~~

- [scaling.csv](scaling.csv) comes from [experiment.cpp](experiment.cpp). Each size has 64 trials with m=n. MT19937-64 starts at seed 896. The finger rank gives the exact head distance for the same partition. The largest size exceeds the contest limit.
- [comparison.csv](comparison.csv) comes from [compare.cpp](compare.cpp). Each row has 24 trials with m=n=16384. MT19937-64 starts at seed 20261215. In mixture rows, column k corresponds to h in the papers. The uniform row uses 0 as a placeholder. The list distance excludes the interval scan. Tree edges count downward search and update traversals. Rotations exclude construction. Runs count intersected records.
- The two programs fix update values and exponents at one and the modulus at seven. Neither implementation coalesces accidentally equal adjacent runs. Counts describe structurally different events and do not measure wall-clock speed.

## 3. Typesetting · 排版

Both papers and the README plot use [layout.typ](layout.typ) and [scaling.csv](scaling.csv). We used Typst 0.15.2 with Arial, Microsoft YaHei, SimSun and Libertinus Serif. Run from the repository root.

~~~sh
typst compile paper.typ paper.pdf
typst compile paper-en.typ paper-en.pdf
typst compile crossings.typ crossings.svg
~~~

中文稿、英文稿和首页图表共用排版文件和实验数据。修改 CSV 后需重新编译这三个文件。

## 4. Contest generator · 题面生成器实测

取 n=m=100000，V=1000000000。下表数值为边界跨越总次数。表头列由指针当前的段排名精确计算，比较的是相同分段状态下的两种起点。第三列是移动指针走到本次左端点的代价。两种策略都需处理最后一列的区间内部。

| seed | 表头到 l | 上次 r 到 l | l 到 r |
|---:|---:|---:|---:|
| 0 | 4190363 | 732984 | 615135 |
| 7 | 3248295 | 684517 | 662933 |
| 833333337 | 3333700000 | 33337 | 0 |
| 1000000006 | 4011787 | 1292581 | 1193109 |

固定点种子满足 (7s+13) mod 1000000007 = s。此时每次都是同位置的单点赋值，只有第一次需要移动。这一行展示相关性，不能当成随机模型的典型数据。
