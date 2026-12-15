#import "layout.typ": *
#set document(title:"A Linear Expected-Time Bound for the Moving-Finger Chtholly List")
#show: article.with("en")
#title[A Linear Expected-Time Bound for the #linebreak() Moving-Finger Chtholly List]
#label[Range assignment, boundary lifetimes, and a splay-tree extension for correlated endpoints]
#panel[
#tag[Abstract.] Range assignment can erase many run boundaries at once. Even so, repeatedly finding the left endpoint from the head of a linked list incurs a logarithmic factor under uniform sampling. We keep a finger at the run containing the previous right endpoint and count changes of side during the lifetime of each boundary. For an array of length $n$ and $m$ operations, the expected structural cost is $Theta(n+m)$ and the space bound is $O(n)$. The two endpoint draws are independent samples from any fixed distribution, and an independent assignment occurs with fixed positive probability. We then consider correlated endpoints and show when a splay tree reduces the cost of locating a run.]
= 1. CF896C and two standard implementations
Codeforces 896C [1] specifies $n,m$, a seed and a bound $V$. A generator produces the initial array and a sequence of operations on closed intervals $[l,r]$. Each operation adds a constant, assigns a constant, asks for the $k$-th smallest entry, or asks for $sum_(i=l)^r a_i^x mod y$. The limits are $n,m<=10^5$ and, for power sums, $1<=x,y<=V<=10^9$.

A Chtholly tree (ODT) partitions the array into constant runs. Each record stores the two endpoints and a value. An update splits runs at its edges, then either increments each covered run or replaces all of them with one run. Queries use the length of each intersection. We start with singleton runs and retain adjacent runs that happen to have equal values.

#tag[Ordered sets and lists.] An ordered set keyed by run starts supports predecessor search [2]. A doubly linked list makes local insertion and deletion cheap, but a scan from the head may repeatedly pass the same runs. The table assumes $m=n$, two independent uniform draws before sorting, independent assignments with constant positive probability, linear construction, linear weighted selection and a fixed exponent bound.
#results(false)
#tag[Scope.] Given the sizes and value bound, the seed fixes the sequence. We charge constant time for word multiplication and remainder. The expectations above refer to the stated probability model. Section 2 derives the baselines. Sections 3 and 4 present the moving finger and prove its bound. Section 5 changes the endpoint model.

#pagebreak()
= 2. Cost of an ordered set and a head scan
Let $S_t$ count all runs before operation $t$, and let $K_t$ count those it intersects. A cut between positions $i$ and $i+1$ has a live boundary whenever the two positions belong to different runs. A lifetime begins when a boundary appears and ends when an assignment crosses the cut. Reopening the same cut starts another lifetime. There are $n-1$ initial boundaries and at most two new ones per step. Both the number of lifetimes and the total number of deletions are bounded by
$ B=n-1+2m. $

#tag[Scanning the interval.] Let $X_t=K_t-1$ count live boundaries crossed by the interval and $Y_t$ count those deleted. An assignment occurs independently with probability $p>0$. Conditional on the past and the interval, the expected deletion count is $p X_t$. Thus $E sum_t X_t<= B/p$. For both baselines the remaining question is how much work precedes the scan.

#tag[Counting live runs.] Take $m=n$ and uniform draws. Fix a cut $i$ and write $u=i/n$. Each step deletes a live boundary at this cut with probability $q_i=2p u(1-u)$. After a birth, future draws are fresh. Its expected number of remaining live steps, including the deletion step, is at most $1/q_i$. A birth requires at least one endpoint at $i$ or $i+1$, which has probability at most $4/n$ per step. Including the initial boundary, each cut therefore has at most five lifetimes in expectation. Conditioning on the start of each possible lifetime and summing yields
$ E sum_(t=1)^n S_t <= n+5 sum_(i=1)^(n-1) 1/q_i = O(n log n). $

#tag[Ordered set.] Insert initial keys in order with correct hints in linear time. Each operation needs a constant number of logarithmic searches or insertions. Erasing by iterator costs amortized constant time per erased run. Combining the scan bound with concavity gives
$ E sum_t log(1+S_t) <= n log(1+(E sum_t S_t)/n) = O(n log log n). $
This is an upper bound for this implementation. Ordinary unhinted insertions can already cost $Theta(n log n)$ during construction.

#tag[Head scan.] A constant number of full passes per step gives an $O(n log n)$ upper bound. For the reverse inequality, count only the initial lifetime at each cut in the left half. A walk from the head to $l$ crosses cut $i$ precisely when it is still live and both endpoint draws are on its right. For $i<=n/2$, the expected contribution is
$ (1-u)^2 sum_(j=0)^(n-1)(1-q_i)^j = (1-u)^2 (1-(1-q_i)^n)/q_i = Omega(n/i). $
Indeed, $(1-q_i)^n<=e^(-p i)$. Summing the harmonic series gives the matching lower bound.

#pagebreak()
= 3. Keeping a finger at the previous right endpoint
A head scan pays for every preceding run even when two successive operations visit the same run. We retain one iterator in the doubly linked list. Write $r_(t-1)$ for the previous right endpoint and set $r_0=1$. At the start of step $t$ the finger points to the run containing $r_(t-1)$.

#panel[
#tag[Algorithm 1. One operation]
1. Walk left or right from the finger to the run containing $l$. For an update, split at $l$ if necessary and take the right piece as the first covered run.
2. Walk right to the run containing $r$. For an update, split off any part strictly beyond $r$. A query only needs the lengths of the intersections.
3. For addition, increment the covered runs. For assignment, move the finger to the first covered run, erase the rest and extend the retained run through $r$. For a query, use the reduction below.
4. Unless an assignment already repositioned the finger, leave it at the run found in step 2.]

#tag[Example.] Suppose the current runs are $[1,2],[3,5],[6,6],[7,10],[11,12]$ and the last right endpoint was 9. An assignment to $[5,8]$ walks left across two boundaries to $[3,5]$, splits at 5 and 9, then replaces the three middle pieces by $[5,8]$. The finger now points to this run. A subsequent query on $[6,7]$ crosses no boundary during either search or scan.

#tag[Queries.] A run $[a,b]$ with value $v$ contributes weight $w=min(b,r)-max(a,l)+1$. For a power sum, accumulate $w(v^x mod y)$ modulo $y$. For the $k$-th smallest entry, perform weighted selection on $(v,w)$ pairs. Use groups of five [3] and select the ordinary median of the group medians by record count. Partition by value and use cumulative weights to choose a side or return the pivot. Each complete group contributes at least three records to the closed side containing its median. After rounding, either strict side has at most $7K/10+O(1)$ records. The worst-case recurrence is
$ T(K)<=T(ceil(K/5))+T(7K/10+O(1))+O(K)=O(K). $

#tag[Correctness and cost.] Splitting copies values, assignments replace exactly the covered runs, and each query weight is the multiplicity of the value in that run. The list remains a partition and the finger ends on the run containing $r$. Let $D_t$ be the number of boundaries between the old finger and $l$. Including construction and deletion, the structural cost is $Theta(n+sum_t(D_t+K_t))$. Modular exponentiation adds $O(sum_(t:"op"_t=4) K_t log(1+x_t))$, at most 30 binary iterations per visited run in the contest.

#pagebreak()
= 4. Proof of linear expected time
#panel[#tag[Main theorem.] At each step draw two positions independently from a common fixed distribution, independently of the past, then sort them into $l,r$. Let an assignment occur independently with fixed probability $p>0$. Algorithm 1 takes $Theta(n+m)$ expected structural time and $O(n)$ space. When $m=n$ the expected amortized cost is $Theta(1)$ per operation.]

The previous right endpoint helped shape the current partition. Treating the finger as a uniformly chosen list node would ignore this dependence. We use independence only for the fresh draws, after conditioning on the current state.

#tag[Lemma. Changes of side during a lifetime.] Choose one side of each cut in advance. Suppose a boundary is present at the start of steps $s$ through $e$, including the deletion step if there is one. A boundary born after the last operation incurs no further cost. For a nonempty lifetime, record the side of the cut occupied by each term in
$ r_(s-1),l_s,r_s,l_(s+1),r_(s+1),dots,l_e,r_e. $
Every change of side accounts for a crossing during location or within an interval. A split at an endpoint creates a boundary locally without walking over it. The first term accounts for at most one transition. Every other change has an endpoint on the chosen side, and each occurrence of an endpoint participates in at most two changes.

Let $Z_t$ be the number of endpoint occurrences on chosen sides, summed over all cuts live just before step $t$. Summing the preceding count over lifetimes gives the deterministic inequality
$ sum_t (D_t+X_t) <= B+2sum_t Z_t. $

#tag[Proof of the main theorem.] Choose the side of smaller probability mass at each cut and call this mass $u<=1/2$. Only the proof needs to know which side was chosen. Conditional on the past, a live cut receives an expected $2u$ endpoint occurrences on this side. Its deletion probability is $2p u(1-u)$. Even for $u=0$,
$ 2u <= (2/p) dot 2p u(1-u). $
Sum over live boundaries, take expectations and then sum over time. This gives
$ E sum_t Z_t <= (2/p) E sum_t Y_t <= 2B/p, quad E sum_t (D_t+X_t) <= (1+4/p)B. $
The cost formula in Section 3 proves the upper bound. Explicit construction and processing each operation give the matching lower bound for this algorithm. The list and the query buffer each hold at most $n$ records. This proves the theorem.

#tag[Interpretation.] A boundary near an edge may live for a long time. The finger rarely has to return to its low-mass side. Restarting at the head forces that return for every search, which is exactly where the lifetime argument would fail.

#pagebreak()
= 5. Extension to correlated endpoints and splay trees
Allow the two draws within a step to be dependent. Conditional on the past, let $c_i$ be the probability of crossing a live cut, $d_i$ the probability of crossing it with an assignment, and $z_i$ the expected number of endpoint occurrences on its preselected side. Suppose at every step
$ d_i>=p c_i, quad z_i<=kappa c_i, quad p>0, quad kappa>=1. $
Here $p$ is fixed. Section 4 gives $kappa=2$ for independent draws. The same charging argument yields $E sum_t X_t<=B/p$ and $E sum_t Z_t<=kappa B/p$.

#tag[Locating a run.] Finger search has a long history [4]. Store runs by their starts in a splay tree. Insert singleton runs in descending order from an empty tree. First access the run containing $l$ and splay it to the root. Each later access visits a neighboring key. A split inserts the immediate successor. Assignment repeatedly deletes the successor of the retained run. After deleting the root, splay the maximum of its left subtree before attaching the right subtree. At the end the root contains $r$.

Cole’s dynamic finger theorem [5] charges amortized $O(log(2+d))$ for rank distance $d$ between consecutive accesses. The first search has rank distance at most $D_t+1$. The remaining $O(K_t)$ accesses have constant rank distance. The structural cost is $O(n+sum_t(K_t+log(2+D_t)))$. Concavity now gives
$ E sum_t log(2+D_t)<=m log(2+(1+2kappa/p)B/m). $
Since $m log(1+n/m)=O(n)$, the expected cost is $O(n+m log(2+kappa))$.

#tag[Tail bound.] Set $H_t=X_t+Z_t/kappa$ and $lambda=p/(12n)$. Given the past, $E_t H_t<=2 E_t Y_t/p$, with $H_t<=3n$ and $Y_t<=n$. For $u,v in [0,1]$, chord bounds give $exp(u-v)<=1+2u-(1-e^(-1))v$. Hence $E_t exp(lambda H_t-Y_t/n)<=1$. Iterating and applying Markov’s inequality shows that, with probability at least $1-delta$ for $0<delta<1$,
$ sum_t H_t <= (12/p)(B+n ln(1/delta)). $
Substitution in the crossing and concavity bounds gives $O(n+m log(2+kappa)+n ln(1/delta))$ for the splay tree. For fixed $kappa$ the list satisfies this bound as well.

#tag[A strict separation.] Let $m=n$ and pick one of the four operation types independently and uniformly. Each step chooses the full interval with probability $1/h$ and otherwise a uniform singleton among the first $h$ positions. Let $8<=h<=n$ be a multiple of eight. We can take $kappa=2h$, while the middle cut of the prefix requires $kappa>=h$. The expected costs are $Theta(n h)$ for the list and $Theta(n log(2+h))$ for the tree. We prove the lower bounds next.

#tag[Experiment.] For $n=m=16384$ and $h=4096$, the list crossed 1107.59 boundaries per search on average over 24 trials. The tree averaged 28.60 downward edge traversals and 28.88 rotations per operation. These count different events and cannot be read as speedup factors.

#pagebreak()
= 6. Comparison lower bound and experiments
For step $t>=2$, condition on the last $min(h,t-1)$ operations being singletons. This has probability at least $(1-1/h)^h$. If $t<=h$, all original boundaries remain. Otherwise, omitting the most recent operation leaves $h-1$ draws. Each of the first $h$ positions received a singleton assignment with probability $1-(1-1/(4h))^(h-1)$, bounded below by a positive constant. Such a position occupies a separate run. With constant probability the previous draw lies in the first quarter of this prefix and the current operation is a singleton in its last quarter. The list therefore crosses $Omega(h)$ boundaries in expectation per such step, matching the $O(n h)$ total from the counting argument.

Consider a locator restricted to binary or ternary comparisons. Given the past and a singleton order-statistic query, each of the $s$ singleton runs in the prefix is selected with probability $1/h$. The entropy of the run identifier is at least $(s/h)log_2 h$, so the mean decision-tree depth is at least this quantity divided by $log_2 3$. The preceding event implies $E s=Omega(h)$, and this query has probability $(1-1/h)/4$. The total lower bound is $Omega(n log h)$. It does not cover direct addressing or algorithms that need not identify a run.

#tag[Figure 1. Mean boundaries crossed while locating the left endpoint under uniform draws]
#chart(false)
We used $m=n$ and 64 trials per size with MT19937-64 seeded by 896. We measured both starting positions on identical partitions. As $n$ grew from 256 to 131072, head scans rose from 13.39 to 36.92 crossings per operation. The finger averaged 7.28 and 8.61 at the two extremes. The shared interval scan is excluded. The last size exceeds the contest limit. The repository also includes correlated-endpoint experiments in comparison.csv.

#tag[Limitations.] The contest recurrence $s'=(7s+13) mod 1000000007$ has a fixed point at 833333337. No linear bound over seeds or for each seed is proved here. Without assignments, repeated full-range queries can still cost $Theta(n m)$. This preprint reports local tests only.

#refs(false)
