**_| [Canvas Page](https://canvas.sussex.ac.uk/courses/39278/pages/overview-and-reading-unit-6?module_item_id=1685510) | [Video Lecture](https://sussex.cloud.panopto.eu/Panopto/Pages/Viewer.aspx?id=5febbfde-b575-48f1-8a9c-b4fa00d65230) |_**

This week we will look at the fundamental data science problem of finding the similarity of data points. We will cover a number of similarity and distance measures including Jaccard's measure and cosine measure. We will look at how these might be applied in different applications including document similarity. We will consider different representations including bag-of-words and shingles.

Then we will introduce the technique of minhashing, which reduces the size of representations whilst preserving Jaccard similarity between sets. Finally, we will consider locality sensitive hashing, which enables fast nearest-neighbour search.

---
#### Learning Outcomes
- Understand and apply the Jaccard and cosine measures of similarity.
- Understand the theory of minhashing as an efficient method for analysing similarity on large datasets.
- Understand locality sensitive hashing.
---
## Background Reading
Leskovec, Rajaraman and Ullman (2014) Mining of Massive Datasets ([1](https://www.lamsade.dauphine.fr/~litwin/cours98/Doc-cours-clouds/Ullman%20Mining%20Massive%20Data%20Sets.pdf))
- Chapter 3 - Finding Similar Items (pages 71 to 129)
#### Additional
- [x] [Video on MiniHashing](https://www.youtube.com/watch?v=96WOGPUgMfw)
---
# Lecture
- **_| [[lecture6.pdf]] |_**
---
Applications of similarity and similarity analysis;
- **Documents:** plagiarism, search engines (same/similar page)s. 
- **Filtering:** purchases, movie ratings/suggestions
- **Clustering:** Whole population analysis and group members. Not a strict similarity between all members. 
---
### Theoretical Notions of Similarity
We are working with boolean features. For example, a customer $C_i$ either has or hasn't purchased some item $S_j$. This naturally leads to set–theoretic notions of similarity.

We can think of customers ($C_i$) as sets (${S_1, ..., S_n}$)
$$
C_1 = {S_1, S_2, S_4} \\
C_2 = {S_1, S_2, S_3, S_5}
$$
---
### Jaccards Similarity 
Jaccard’s measure evaluates the similarity between two sets by calculating the ratio of the cardinality (size) of their intersection ($\cap$) to the cardinality of their union. The intersection represents the items that appear in both sets, while the union ($\cup$) represents all unique items appearing in either set. To avoid double-counting overlapping elements when calculating the union, the size of the intersection is subtracted from the combined sizes of the two individual sets:

$$Jacc(C_1, C_2) = \frac{|C_1 \cap C_2|}{|C_1 \cup C_2|} = \frac{|C_1 \cap C_2|}{|C_1| + |C_2| - |C_1 \cap C_2|} = \frac{2}{5}$$
> (Note: Vertical bars $\vert{} \cdot \vert{}$ denote set cardinality, or size).

**Special Cases**
- **Identical Sets ($Jacc = 1$):** When two sets share the exact same items (e.g., two customer cohorts with identical attributes), the intersection and the union are equal, resulting in $Jacc(C_1, C_2) = \frac{5}{5} = 1$.
- **Disjoint Sets ($Jacc = 0$):** When two sets are completely independent and share no common items, there is no intersection, resulting in $Jacc(C_1, C_2) = \frac{0}{5} = 0$.
---
#### Algorithm for Jaccard's Measure (Set)
The complexity for Jaccard's is dependent on the data structures used. 
##### Lists
For lists we have two sets ($n$ & $m$), we loop through the first list ($n$) and compare we item to the set of items in the other ($m$). The first loop mandates a complexity of ($n$). In Python and when working with lists, `if item in` executes a loop through the second list, resulting in $O(n+m)^2$, or $O(n^2)$ is the sets are of equal length. 

The interaction is incremented from matches between the lists. The union is simply the length of the two sets minus the intersection clashes. 

Note, the complexity could be better if the lists are sorted in some advantageous way. 

```
def jaccard(C1, C2): 
	int=0 
	union=0 
	for item in C1: 
		if item in C2: 
			int+=1
	union=len(C2)+len(C2)-int
	return int/union

```

---
### Jaccard's Bags
Bags (multisets) are an extension of standard sets that allow items to appear more than once—for example, a customer's supermarket basket containing multiple units of the same product, or a document with repeated words. This can also be generalised to non-negative real-valued weights/scores.

To represent multiple bags, we move from binary indicator matrices into a count (characteristic) matrix:
$$
\begin{array}{c c c}
 & C_1 & C_2 \\
S_1 & 1 & 0 \\
S_2 & 0 & 1 \\
S_3 & 2 & 2 \\
S_4 & 1 & 2 \\
S_5 & 0 & 0 \\
S_6 & 0 & 1 \\
\end{array}
$$
**Intersection ($\vert{}C_1 \cap C_2\vert{}$):** Computed by taking the **minimum** count ($\min(S_{i1}, S_{i2})$) for each item $i$, representing the shared overlap between the two bags.

**Union ($\vert{}C_1 \cup C_2\vert{}$):** Unlike standard sets where duplicates are collapsed to $1$, bag union preserves multiplicity without double-counting the shared overlap. Adding the two bags together ($\vert{}C_1\vert{} + \vert{}C_2\vert{}$) counts the overlapping items twice, so we subtract the intersection once. Element-by-element, $S_{i1} + S_{i2} - \min(S_{i1}, S_{i2})$ simplifies directly to $\max(S_{i1}, S_{i2})$—meaning **each item contributes the larger of its two counts** to the union.
$$Jacc(C_1, C_2) = \frac{|C_1 \cap C_2|}{|C_1| + |C_2| - |C_1 \cap C_2|} = \frac{\sum_i \min(S_{i1}, S_{i2})}{\sum_i (S_{i1} + S_{i2} - \min(S_{i1}, S_{i2}))} = \frac{3}{7}$$
---
#### Algorithm for Jaccard's Measure (Bag)
#### Dictionary
The distinction and benefit of using Dictionaries is that the second loop is not required as we can go direct access into the key-element pairs. This reduces the complexity to $O(n)$.

Technically, it is something like $O(3n)$ as we increase the number of calls to `maketotal` which requires a loop through the dict, however, we tend to drop the constants when calculating complexity. 

However, the is a possible complexity here and this is if a poor hash function was used to create the dictionaries in the first place. A collision occurs when a key maps to the same memory slot index. Then this occurs the actual items are stored in a list. Worst case scenario entails a hash function that routes all elements into the same slot and therefore list, resulting in an additional $O(n)$ turning the complexity back to $O(n^2)$.

```
def maketotal(dict1):
    total=0
    for item in dict1:
        total += dict1[item]
    return total

def jaccard(dict1,dict2):
    intersection={}
    for item in dict1.keys():
        if item in dict2.keys():
            intersection[item]=min(dict1[item],dict2[item])
            
    intersectiontot=maketotal(intersection)
    union = maketotal(dict1)+maketotal(dict2)-intersectiontot
    return intersectiontot/union
```

> Note, the distinction between Jaccard's with Sets and Bags is really important for the example. We have to use Bags when working on a problem that allows duplication of elements, i.e. shopping, letters of words (bow). Trying to use Set would result in a loss of information and resolution.
---
### Cosine Similarity
Cosine similarity measures the similarity between two vectors by calculating the cosine of the angle ($\theta$) between them, using the **dot product**:
$$\boldsymbol{v} \cdot \boldsymbol{w} = \sum_{i=1}^{n} v_i w_i$$
**Range & Interpretation:** Passing the angle into $\cos(\theta)$ yields a normalised value between **$-1$ and $1$** (or **$0$ and $1$** when all vector values are non-negative, such as item counts in a supermarket basket).
- Two vectors that are perfectly perpendicular (orthogonal) have an angle of $90^\circ$, giving $\cos(90^\circ) = 0$ (no similarity).
- Conversely, two vectors pointing in the exact same direction have an angle of $0^\circ$, giving $\cos(0^\circ) = 1$ (maximum similarity).
$$\cos(\theta) = \frac{\boldsymbol{v} \cdot \boldsymbol{w}}{\sqrt{(\boldsymbol{v} \cdot \boldsymbol{v})(\boldsymbol{w} \cdot \boldsymbol{w})}} = \frac{\boldsymbol{v} \cdot \boldsymbol{w}}{\Vert{}\boldsymbol{v}\Vert{} \Vert{}\boldsymbol{w}\Vert{}}$$
While easiest to visualise in 2D space, cosine similarity scales directly to any number of dimensions ($n$).

To compute cosine similarity between two customers, we treat each customer's full column in the characteristic matrix as a vector.

Because the raw dot product is sensitive to vector magnitude (e.g., a customer who buys in bulk will naturally have larger dot products), we divide it by the product of the two vectors' **Euclidean norms (lengths)**—computed as the square root of each vector dotted with itself ($\Vert{}\boldsymbol{v}\Vert{} = \sqrt{\boldsymbol{v} \cdot \boldsymbol{v}}$). This isolates the _direction_ (purchasing pattern) from the _scale_ (total quantity bought).

---
#### Algorithm for Cosine Measure
The implementation for Cosine Similarity has a complexity of $O(n)$. This is because all of the computations and data transfers can be achieved in a single loop of $n$. The dot product can be run between edge vector and thus the self dot product can also be computed in the same run. 

```
def naiveCosine(a, b): 
	num = 0 
	d1 = 0 
	d2 = 0
	for i in range(len(a)):
		num += a[i] * b[i] 
		d1 += a[i] * a[i] 
		d2 += b[i] * b[i]
	return num / (d1 * d2) ** 0.5
```

---
### Similarity of Two Strings
Strings can be modelled as a bag-of-characters, or even a bow-of-words for long strings (documents. )

"a dictionary is a compact sparse representation for a bag but it is equivalent to the dense matrix representation"
- Data with mostly zeros is sparse. 
- Sparse vectors are generally represents as dicts because you can "discard" all the zero entries and just model the observed values. 
- However, for things like Jaccard or Cosine similarity, the dictionary representation is equivalent to a dense representation because because zeros contribute nothing to dot products ($\sum v_i w_i$), minimums ($\min(0, x) = 0$), or sums, meaning the result would be the same. 
---
### Disadvantages of Using Bags for Text
Bags do not take account of work or character word. This because the vector representations and can misleading on the content and intent. 

Additionally, it the unit is too granular, the elements can be too common across strings and documents. Common elements, such as "a", "and", "the", to not provide context to the strings meaning but still result in similarity between vectors. 

---
### Shingling
Instead we could using bag-of-ngrams, e.g. unigram = 1 word, bigram = 2 words, trigram = 3 words. This allows us to combine chains of characters or words to retain more context and meaning. 

Alternatively, we can do the other way and use parts of words to build up context. E.g. john loves mary -> "joh", "n lo", "ves" " ma", "ry"

These singles encode work meaning but also allow the combination between word to be encoded where it jumps over between works. Shingles of 5 to 9 and often used. 

---
### Similarity for Large Documents
To produce an efficient way of analysing similarity for all pairs of documents in a collection, we start with a set version of Jaccard similarity.

We start by building out a huge single table. Along the columns we have the documents ($C_n$) and for the rows we have the shingles ($S_n$) given we are working with Set, the shingle entries are binary. 

We want to set the shingle size large enough to minimise ambiguity and minimise the probability of a given shingle appearing in any given document. This means that when a shingle does appear in a document, the signal that it represents that document is strong. 
$$ \begin{array}{c c c c c c} & & \text{documents} & & & \\ & C_1 & C_2 & C_3 & C_4 & \cdots \\ S_1 & 1 & 0 & 0 & 1 & \\ S_2 & 0 & 0 & 1 & 0 & \\ \text{shingles} \quad S_3 & 0 & 1 & 0 & 1 & \\ S_4 & 1 & 0 & 1 & 1 & \\ S_5 & 0 & 0 & 1 & 0 & \\ \vdots & & & & & \\ \end{array} $$
---
### Hashing Shingles
The ASCII character set has 128 character. If we use 1 byte per character, a 9-shingle will take 9 bytes, of which, most shingles will never occur. 

We can use a hash function to compress the 9-shingles to numbers in the range 0 -> $2^{32} – 1$. This makes the likelihood of hashed values more likely to occur. 

Resultantly, this number can be stored in 4 bytes. However, this is still a hugely sparse representation and we need more compression if we have lots of documents to analyse. 

---
### Minhashing
A technique for constructing small signatures from large sets whilst preserving estimates of similarity

Algorithm for minhashing a set represented by a column of a characteristic matrix: 
1. Pick a permutation of the rows in which we shuffle the rows. 
2. The minhash value of any column is the first row in the permuted order in which the column has a $1$. This is the index scalar of the first positive entry. 
3. Repeat $m$ times to get a minhash signature of length $m$
$$
\begin{array}{c}
\textbf{Original Matrix} \\[0.5em]
\begin{array}{c c c c c}
 & C_1 & C_2 & C_3 & C_4 \\
S_1 & 1 & 0 & 0 & 1 \\
S_2 & 0 & 0 & 1 & 0 \\
S_3 & 0 & 1 & 0 & 1 \\
S_4 & 1 & 0 & 1 & 1 \\
S_5 & 0 & 0 & 1 & 0 \\
\end{array}
\\[1.5em]
\swarrow \text{ Permutation 1} \qquad\qquad\qquad \text{Permutation 2 } \searrow
\\[1em]
\begin{array}{c c c c c}
 & C_1 & C_2 & C_3 & C_4 \\
S_2 & 0 & 0 & 1 & 0 \\
S_5 & 0 & 0 & 1 & 0 \\
S_3 & 0 & 1 & 0 & 1 \\
S_1 & 1 & 0 & 0 & 1 \\
S_4 & 1 & 0 & 1 & 1 \\
\hline
\mathbf{MH} & \mathbf{4} & \mathbf{3} & \mathbf{1} & \mathbf{3} \\
\end{array}
\qquad\qquad
\begin{array}{c c c c c}
 & C_1 & C_2 & C_3 & C_4 \\
S_4 & 1 & 0 & 1 & 1 \\
S_3 & 0 & 1 & 0 & 1 \\
S_2 & 0 & 0 & 1 & 0 \\
S_1 & 1 & 0 & 0 & 1 \\
S_5 & 0 & 0 & 1 & 0 \\
\hline
\mathbf{MH} & \mathbf{1} & \mathbf{2} & \mathbf{1} & \mathbf{1} \\
\end{array}
\end{array}
$$
In the end we build up something like this where the row shingles are replaced with minhash scalars giving the entities a new representation. Recalling that the shingles could be billions of rows, we a building the number of rows from 0. 
$$ \begin{array}{c|cccc} \textbf{SIG} & C_1 & C_2 & C_3 & C_4 \\ \hline \text{MH}_1 & 4 & 3 & 1 & 3 \\ \text{MH}_2 & 1 & 2 & 1 & 1 \\ \end{array} $$
---
#### Minhash Permutations
In practice, $m$ will be much less than the dimensionality of the matrix (and much much less than the number of possible permutations). 

Let say we set $m$ to $100$:
- By minhashing we have reduced the dimensionality of the characteristic matrix
- Originally: e.g. $2^{32}$ Boolean values, each Boolean takes $1$-bit so $224$ bytes ($=17$MB) per column
- In minhash signature: each integer $< 2^{32}$ so can be stored in $4$ bytes so $400$ bytes per column
---
#### Computing Minhash Signatures
In practise it is not feasible to permute a large matrix explicitly. The computation cost of shuffling several matrixes with billions of rows several times would be too large. However, we can simulate the effect of a random permutation using a hash functions $h(r)$. Whilst there will be some collisions, we can maintain the fiction that our hash function h permutes row r to position h(r). So instead of $m$ random permutations, randomly choose $m$ hash functions on the rows

1. **Define the existing Characteristic Matrix ($M$):** Let $M_{r,c}$ be the element of the characteristic matrix for the $r$-th element (row, shingle) and the $c$-th set (column, document).
2. **Define the Signature Matrix ($SIG$):** Let $SIG_{i,c}$ be the element of the signature matrix for the $i$-th hash function (row) and the $c$-th set (column).
3. **Initialize the Signature Matrix:** Set $SIG_{i,c} = \infty$ for all hash functions $i$ and all columns $c$.
4. **Update Signatures Row-by-Row:**
```
FOR each row r:    # billion rows
	FOR each hash function h_i:    # m=100
		compute h_i(r)
		FOR each column c:    # documents
			IF c has a 0 in row r:  # original matrix
				do nothing
			ELSE:
				SIG[i, c] = MIN(SIG[i, c], h_i(r))
```

To quickly summarise, the algorithm loop through all the existing shingle derived rows, for each row it loops through all of the hash functions $h_i(r)$ and for each column deposits the lowest hash-value: `MIN(SIG[i, c], h_i(r)`. It should be noted, that due to the structure for running through $r$ first, the $MH_n$ values could be overwritten with a lower `MIN(SIG[i, c], h_i(r)` all the way until the end of the algorithm. However, in reality, overwrite are only possible where a shingle occurs, and given most of the billion rows are empty, this shouldn't be a large number. 

This leads us on the nuance of complexity. In theory, it is $O(r*i*c)$, however, it is unlikely the the characteristic will be stored as a dense matrix, instead, using a data structure like a dictionary (sparse). The sparse representation skips out unpopulated shingle rows but it also condenses the columns represent in the characteristic matrix:

```
sparse_matrix = { row_14: [doc_1, doc_5], # 2 active columns in this row row_890: [doc_1, doc_2, doc_9], # 3 active columns in this row }
```


```
for r, active_docs in sparse_matrix.items(): # Visits each active row once
	for c in active_docs: # Visits each non-zero entry once
		for i in range(m): # Runs m hash functions per non-zero entry
            SIG[i][c] = min(SIG[i][c], h[i](r))
```

This means that the complexity transforms to strictly $O(\text{non-zero entries in } M \times i)$. The $r$ and $c$ loop to not exist anymore, instead we loop through the non-entries two times and drop the constant. The complexity scales by the non-zero entries multiplied by the number of hash functions. 

NOTE: $O(\text{non-zero entries} \times m)$ is the same are $O(r \times c \times m)$. If writing $O(r \times c \times m)$ is would be important to stress that $r$ and $c$ refer to the active entries. Equally is using "non-zero entries" it is to good to explain what that means 
$$\text{non-zero entries in } M \;\equiv\; r_{\text{active}} \times c_{\text{active}}$$
---
#### Minhashing and Jaccard Similarity
The probability that the minhash function for a random permutation of rows produces the same value for two sets equals the Jaccard similarity of those sets.
$$ \begin{array}{c c c c c} & C_1 & C_2 & C_3 & C_4 \\ S_1 & 1 & 0 & 0 & 1 \\ S_2 & 0 & 0 & 1 & 0 \\ S_3 & 0 & 1 & 0 & 1 \\ S_4 & 1 & 0 & 1 & 1 \\ S_5 & 0 & 0 & 1 & 0 \\ \end{array} $$
For any given pair of columns:
- Type $X$ rows have a $1$ in both 
- Type $Y$ rows have different values 
- Type $Z$ rows have a $0$ in both

For sparse matrices, most rows for most pairings will be type $Z$

It is the ratio of type $X$ to type $Y$ rows that determine $Jacc(C_i,C_j)$ and also the probability that $h(C_i) = h(C_j)$
$$Jacc(C_3, C_4) = \frac{X_{3,4}}{X_{3,4} + Y_{3,4}} = \frac{1}{5}$$
In a random permutation, the probability that we meet a type X row before we meet a type $Y$ row is also $X_{3,4}/(X_{3,4}+Y_{3,4})$

If we do meet a type X row before we meet a type Y row, then we get $MH(C_3) = MH(C_4)$

So, if we carried out ALL random permutations, the proportion of matches in the minhash signatures for 2 objects would equal Jaccard similarity

For a random selection of permutations, proportion of matches will estimate the Jaccard similarity

> This is verification that minhashing is a valuable tool. If we want to do Direct Jaccards similarity on 10 million webpages to find duplicates and each page contains 100,000 shingles (rows) then every doc is a massive sparse column of 100,000 zeros and ones. Comparing all pairs directly takes too much memory and CPU time.
> 
> Minhashing, through some preproccessing, allows us to run 100 permutations to create a compression signature version of the table with just 100 rows (`SIG`).

---
#### MinHash vs Cosine
Given the MinHash process results in creating these column-wise signature vectors, it is really to think that cosine similarity could be applied to compute a better version of similarity. After all, MinHashing establishes similarity through exact matching but similarity is a range, not an exact. 

However, this is not correct. Cosine similarity and MinHashing are parrell tecniques designed two different types of data (sets vs. weighted vectors) and two different similarity metrics.

In a standard numerical vector (like a TF-IDF vector used for Cosine similarity), the numbers represent **quantities or weights**—so `4.9` and `5.0` are close, while `5.0` and `9,000` are far apart.

In a MinHash signature, the numbers are just arbitrary row IDs / hash buckets. A match (`310 == 310`) means both documents hit the exact same shingle first under that permutation. A mismatch (`310` vs. `311` vs. `9,412`) means they hit _different_ shingles first—and `311` is **no closer** to `310` than `9,412` is. The numbers are categorical. 

This is the same for both theoretical minhashing permutations and hash functions. The outputs of hash functions have no numerical or cordinate value, they are just categorically different. 

---








---
# Lab
### Notebook
To find the empirical constant $c$, you divide the measured runtime by the theoretical complexity function $f(N)$:

$$c = \frac{T(N)}{f(N)}$$
Where:
- **$T(N)$:** The empirical runtime (in seconds) measured for an input of size $N$.
- **$f(N)$:** The dominant growth rate from your Big-O analysis (dropping constants).

The exact empirical translation in code is often something like `constant = elapsed / total_size` 
- **`elapsed`** is $T(N)$ (the measured average runtime in seconds).
- **`total_size`** is $f(N) = n + m$ (the input size dictated by your $O(n + m)$ complexity).
For an algorithm with a different complexity class, `total_size` simply gets replaced by that algorithm's $f(N)$—for example, `elapsed / (n ** 2)` for an $O(n^2)$ algorithm, or `elapsed / (n * math.log2(n))` for an $O(n \log n)$ algorithm.
---
### Exam Practice
- Exam Practice, **Question 2(a)-(e)** from this past exam paper:
	- [[Week/Week_6/Files/Exam/ADS_2026_2.pdf]]
	- [[Week/Week_6/Files/Exam/ADS_2026_solutions2.pdf]]

---
# Readings
