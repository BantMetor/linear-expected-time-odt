#set document(title: "区间赋值下的动态指针搜索：珂朵莉树的期望代价与尾界")
#let ink = rgb("#142940")
#let teal = rgb("#006864")
#let small(body) = text(font: ("Libertinus Serif","Microsoft YaHei"),fill:teal,size:8.8pt,body)
#set page(paper:"a4",margin:(x:23mm,y:23mm),
 header: [#small[数据结构与算法分析   /   研究稿] #h(1fr) #small[CF896C   ·   2026 年 12 月 15 日]
 #v(-4pt)
 #line(length:100%,stroke:0.6pt+teal)],
 footer: context [#line(length:100%,stroke:0.45pt+luma(185))
 #v(-3pt)
 #small[区间赋值下的动态指针搜索] #h(1fr) #small[#counter(page).display("1")  /  #counter(page).final().first()]])
#set text(font:("Libertinus Serif","SimSun"),size:12.5pt,fill:ink,lang:"zh")
#set par(justify:true,leading:0.83em,spacing:1.0em)
#show heading: set text(font:("Libertinus Serif","Microsoft YaHei"),fill:teal,weight:"bold",size:15pt)
#show heading: set block(above:14pt,below:10pt)
#show math.equation.where(block:true): set block(above:0.7em,below:0.7em)
#show link: set text(fill:teal)
#let tag(body)=text(font:("Libertinus Serif","Microsoft YaHei"),size:11.8pt,weight:"bold",fill:teal,body)
#let E=math.bb("E")
#let P=math.bb("P")
#let panel(body)=block(width:100%,fill:rgb("#edf6f5"),stroke:(left:2pt+teal),inset:11pt,body)
#text(font:"Microsoft YaHei",size:22pt,weight:"bold")[区间赋值下的动态指针搜索]
#v(2pt)
#text(size:15pt,fill:teal,font:"Microsoft YaHei")[珂朵莉树的期望代价与尾界]
#v(8pt)
#panel[
#tag[摘要]　区间赋值能一次消除多条段边界，却无法保证连续两次操作的位置接近。本文分别分析区间内部扫描与操作之间的定位。我们用每个切口一侧的期望端点数与跨越概率之比 $kappa$ 描述两种代价的差距。在跨界后赋值的条件概率有正常数下界时，将等值段按左端点存入伸展树，可得 $O(n+m log(2+kappa))$ 的期望结构时间。独立同分布端点给出线性界。对一族混合区间分布，我们证明移动链表需要线性于该参数的定位代价，并给出比较定位模型下匹配的对数下界。另给出不要求各切口独立的有限样本尾界。]
#small[关键词　区间赋值　动态指针　伸展树　摊还分析　条件概率]

= 1　问题与动机
给定长为 $n$ 的数组，依次执行 $m$ 次闭区间操作。操作包含加法、赋值、第 $k$ 小查询及模幂和查询。后者返回 $sum_(i=l)^r a_i^x mod y$，其中 $x,y$ 是正整数。问题取自 Codeforces 896C［1］。本文讨论按位置维护常值段的算法，竞赛中也称珂朵莉树［2］。

单点建表。修改仅在必要时切开左右端点，赋值把所覆盖的完整段替换为一段，查询不切分。相邻段可以取相同值。指针停在上次右端点所在段。记第 $t$ 步相交的段数为 $K_t$，指针到新左端点之间的段边界数为 $D_t$，初始指针位于位置 1。移动链表的结构代价为
$ Theta(n+sum_(t=1)^m (K_t+D_t)). $
若操作仅在首尾两个单点之间交替，$K_t=1$，$D_t=n-1$（首步除外）。即使每一步都赋值，也无法消除中间的边界。这个例子说明定位需要单独分析。

#tag[研究范围]　指针搜索与伸展树的动态指针定理已有经典结果［3，4］。本文使用这些结果，研究区间操作如何产生秩距离，以及跨越概率怎样控制其期望和尾部。算法按操作顺序执行。期望取自明确指定的随机过程，算法自身不抽取随机数。

#tag[主要结论]　令 $m=n$，以 $1/k$ 的概率选择全区间，其余时候在前 $k$ 个位置中均匀选择单点，各类操作等概率。第 5 节证明在同一输入分布下，两种实现的期望结构时间分别满足
$ T_"list"=Theta(n k), quad T_"splay"=Theta(n log(2+k)). $
取 $k=n$ 得到从二次到线性对数的严格差距。另一方面，在独立均匀端点下，两种实现都只需线性期望时间。

#pagebreak()
= 2　由区间操作到有序字典访问

#tag[命题 1]　任意固定的操作序列上，伸展树版本的总结构时间至多为
$ O(n+sum_(t=1)^m (K_t+log(2+D_t))). $
结构时间包含建树、维护分段、查询选择和每段的常数次处理。额外的模幂循环在本节末单列。对数底数不影响渐近界。

#tag[构造]　以左端点为键，每个节点保存一个闭区间及其值。由空树按位置降序插入单点，每个新键都是最小键，插入后伸展至根。第一个节点直接置根。以后每次插入只需一次旋转，建树为线性时间。初始根包含位置 1。

#panel[
#tag[一次操作的访问顺序]

1. 从根按段范围查找包含 $l$ 的节点并伸展至根。若为更新且 $l$ 在段内部，保留左片，将右片作为紧邻后继插入并伸展。
2. 自左向右处理。若当前段需在 $r+1$ 处分裂，插入后继，再把原节点伸展回来。查询只计算交长。
3. 赋值时保留第一段，依次删除其被覆盖的后继。删除根后把左子树最大键伸展为根，接回右子树，并将保留段延长到刚删除段的末端。
4. 若尚未到达 $r$，查找刚处理位置的下一点并伸展。结束时根包含 $r$。
]

#tag[证明]　切分复制原值，保持覆盖和顺序。被删除节点紧邻保留段，故前驱必为保留段。逐次延长后分段仍无空隙。加法逐段修改，赋值逐步合并，查询按交长计数，因而操作语义及根的不变量均由归纳成立。

Cole 的动态指针定理［4］给出从空树开始的搜索、插入、删除序列的摊还总界。相邻访问的秩距离为 $d$ 时计入 $O(log(2+d))$。每步首个搜索距上一步最后位置为 $D_t$，若上步以删除结束，与被删键的秩相差至多再多一位。余下访问只在相邻键间发生，次数为 $O(K_t)$。将建树也纳入访问序列即得命题。这里的对数代价按整段序列摊还，单次访问仍可能很长。

#tag[查询与空间]　把段值与交长组成带权记录。采用五元分组选择［5］，主元按记录数选取，递归方向按累计权重确定。严格一侧至多留下 $7K/10+O(1)$ 条记录，故选择用时 $O(K)$。模幂和每段用二进制快速幂，另付 $O(sum_(t:"op"_t=4) K_t log(1+x_t))$。节点槽按起点复用，含选择缓冲共用 $O(n)$ 个字。

#pagebreak()
= 3　条件跨越概率与期望界
在位置 $i$ 与 $i+1$ 之间设一个切口。两侧属不同段时称它活跃。一次赋值横跨该切口时，活跃期结束。初始有 $n-1$ 个活跃期，每步至多新建两个，所以活跃期总数及总删除数均至多 $B=n-1+2m$。

#tag[假设]　每个切口预先固定一侧。对每一步给定过去历史，记 $c_i$ 为本步区间跨越切口的条件概率，$z_i$ 为本步两个端点落在所选侧的个数的条件期望，$d_i$ 为跨越且赋值的条件概率。只对当前活跃的切口要求
$ z_i <= kappa c_i, quad d_i >= p c_i, quad kappa >= 1, quad 0<p<=1. $
其中参数统一适用于所有历史。单点区间的两个端点计两次。允许同一步内两端点相关。若端点独立来自相同的固定分布，选概率质量较小的一侧，记质量为 $u<=1/2$。此时 $z_i=2u$，$c_i=2u(1-u)$，可取 $kappa=2$。

#tag[引理 2]　记 $X_t=K_t-1$，$Y_t$ 为本步删除的边界数，$Z_t$ 为对所有步前活跃切口求和的所选侧端点数。则
$ sum_t (D_t+X_t) <= B+2 sum_t Z_t. $
#tag[证明]　对一个活跃期，把创建完成时的指针位置和其后各步的左右端点依序写下，直到删除当步或操作结束。每次换侧恰对应一次跨界。第一个位置至多贡献一次，其余每个在所选侧的位置最多参与两次换侧。创建新边界只需局部切分，创建当步不需沿它移动。按活跃期求和即得。

#tag[定理 3]　若 $p$ 是正常数，伸展树的期望结构时间为 $O(n+m log(2+kappa))$。移动链表的相应上界为 $O(kappa(n+m))$。

#tag[证明]　给定历史后对活跃切口求和，再取全期望。由 $sum_t Y_t<=B$ 得
$ E sum_t X_t <= B/p, quad E sum_t Z_t <= kappa B/p. $
引理 2 立即给出链表界。对命题 1 的定位项使用凹性，
$ E sum_t log(2+D_t) <= m log(2+(1+2kappa/p)B/m). $
取 $m>=1$，把对数拆成 $O(log(2+kappa))$ 与 $O(log(1+n/m))$，后一项乘 $m$ 不超过常数倍的 $n$。证毕。即使不存在有限的 $kappa$，只要删除条件成立，利用 $D_t<n$ 仍有 $O(n+m log(2+n))$ 的期望界。

#pagebreak()
= 4　有限样本尾界与紧性

#tag[定理 4]　沿用第 3 节假设，固定 $p>0$。给定 $0<delta<1$，至少以 $1-delta$ 的概率，伸展树的总结构时间为
$ O(n+m log(2+kappa)+n ln(1/delta)). $

#tag[证明]　置 $H_t=X_t+Z_t/kappa$，$lambda=p/(12n)$。有 $0<=H_t<=3n$，$0<=Y_t<=n$，记给定过去历史的条件期望为 $E_t$，则 $E_t H_t<=2 E_t Y_t/p$。对 $0<=u,v<=1$，由 $exp(u-v)=exp(-v)+(exp(u)-1)exp(-v)$ 及指数函数的弦线界，
$ exp(u-v) <= 1+2u-(1-e^(-1))v. $
代入 $u=lambda H_t$、$v=Y_t/n$，右侧条件期望至多为 1，因为 $4/12<1-e^(-1)$。逐步迭代再用 Markov 不等式，得到
$ P(sum_t H_t > (12/p)(B+n ln(1/delta))) <= delta. $
在该事件的补集上，内部扫描由 $sum_t H_t$ 控制。将引理 2 中的 $sum_t Z_t$ 换成 $kappa sum_t H_t$，再像定理 3 那样对时间取凹性界，得到结论。证明不需要同一步中不同切口独立。

#tag[为何会有尾项]　初始全为单点。若头 $h<=m$ 步都是左右端点分居首尾四分之一区域的查询，每步至少扫描半个数组。均匀独立端点与等概率四类操作下，该事件概率至少为常数的 $h$ 次方（取 $n$ 为 4 的倍数）。故对这类逐段算法，置信度提高时确实可产生量级为 $n ln(1/delta)$ 的扫描，直至 $h$ 达到 $m$。

= 5　同一分布上的线性与对数差距

取 $m=n$，$8<=k<=n$，$k$ 为 8 的倍数。各步独立，以 $1/k$ 概率选全区间，否则从前 $k$ 点均匀选一个单点。四类操作独立等概率。每个切口的 $c_i=1/k$，$p=1/4$，可取 $kappa=2k$。在前 $k$ 点的中间切口，两侧的 $z_i$ 均为 1，故最小可用参数为 $Theta(k)$。

#tag[链表下界]　对 $t>=2$，若 $t<=k$，此前无全区间的概率至少为常数，初始中部边界全部保留。若 $t>k$，条件于前 $k$ 步均为单点；其概率也有常数下界。这段历史中除最后一步之外的 $k-1$ 个单点中，每个中部位置至少被一次赋值命中的概率为 $1-(1-1/(4k))^(k-1)$，有正常数下界。命中会保留或重建该点左边界。上一步落在首四分之一、这一步落在末四分之一的概率仍有常数下界。故除首步外每步期望跨越 $Omega(k)$ 条边界。链表总期望为 $Theta(n k)$。

#pagebreak()
#tag[比较定位下界]　把定位限定为通过二元或三元比较确定目标所属段，允许用以往的全部状态。沿用上页的无全区间事件，对前 $k$ 个位置逐点应用同一命中论证，可知其中已有期望 $Omega(k)$ 个长度为一的段。各点的命中事件无需独立。给定过去和本步为单点第 1 小查询，若有 $s$ 个这样的段，则这 $s$ 个结果各有概率 $1/k$，输出段标识的熵至少为 $(s/k)log_2 k$。比较决策树的平均深度至少为该熵除以 $log_2 3$。该查询的概率为 $(1-1/k)/4$（令第 $k$ 小操作的秩在单点上取 1）。对历史取平均，得 $Omega(n log k)$ 总下界，与定理 3 匹配。此结论不约束整数直接寻址或无需确定所属段的算法。

= 6　实验与适用范围
取 $n=m=16384$，每行 24 轮。使用固定种子的 MT19937-64；操作数固定为 1，模数为 7。每轮两版读取同一组操作，核对答案与相交段数。下表报告每步平均事件数。链表列仅计算到左端点的移动，树边列计算搜索及更新时沿子边下降的次数，旋转单列，均排除建树。各列单位不同，不能据此推断耗时倍数。

#align(center)[
#set text(size:10.6pt)
#table(columns:(1.65fr,1fr,1fr,1fr,1fr),align:(left,right,right,right,right),
 stroke:none,inset:(x:6pt,y:4.2pt),fill:(x,y)=>if y==0 {rgb("#d8eeeb")} else if calc.even(y) {rgb("#f2f5f7")},
 [分布 / $k$],[链表移动],[树边下降],[旋转],[相交段],
 [均匀独立],[8.32],[26.94],[28.43],[8.57],
 [混合 4],[5.43],[21.85],[22.13],[6.96],
 [混合 16],[7.86],[20.71],[21.01],[6.19],
 [混合 64],[20.99],[24.96],[25.25],[6.43],
 [混合 256],[72.04],[26.80],[27.10],[6.06],
 [混合 1024],[268.75],[24.63],[24.96],[4.76],
 [混合 4096],[1107.59],[28.60],[28.88],[4.65],
 [混合 16384],[5293.03],[23.66],[23.71],[2.17])
]
混合分布下链表定位随 $k$ 增长显著，树的事件数在这些样本中变化较小。均匀独立时两版已有线性期望界。原题指数至多 $10^9$，快速幂至多 30 轮。生成器采用确定性递推，固定点种子 833333337 会反复产生同一单点赋值。本文没有证明固定种子或均匀种子模型下的线性界。若无跨界赋值，反复全区间查询仍可用时 $Theta(n m)$。

#tag[参考文献与复现材料]
#v(2pt)
#set text(size:9.7pt)
#set par(leading:0.4em,spacing:0.4em)
［1］Codeforces. #link("https://codeforces.com/problemset/problem/896/C")[896C. Willem, Chtholly and Seniorious]. 2017.

［2］洛谷专栏. #link("https://www.luogu.com.cn/article/umiw1fwp")[CF896C 链表实现]，#link("https://www.luogu.com.cn/article/gyxbe23s")[珂朵莉树的复杂度讨论].

［3］Huddleston S., Mehlhorn K. #link("https://people.mpi-inf.mpg.de/~mehlhorn/ftp/Huddleston-Mehlhorn-ActaInformatica.pdf")[A new data structure for representing sorted lists]. Acta Informatica 17, 1982.

［4］Cole R. #link("https://doi.org/10.1137/S009753979732699X")[On the Dynamic Finger Conjecture for Splay Trees. Part II: The Proof]. SIAM J. Comput., 2000.

［5］Blum M. et al. #link("https://doi.org/10.1016/S0022-0000(73)80033-9")[Time bounds for selection]. Journal of Computer and System Sciences 7, 1973.

#link("https://github.com/BantMetor/cf896c-moving-finger")[BantMetor / cf896c-moving-finger]　代码、测试、统计数据及本文源文件。
