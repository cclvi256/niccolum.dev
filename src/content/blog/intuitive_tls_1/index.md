---
title: "Intuitive TLS (I): The cryptographic bedrock"
description: A brief, intuitive introduction to the cryptographic foundations of TLS
publishDate: 2026-01-09T00:00:00Z
tags: 
- Crypto
- Network
- Cybersecurity
---

As a developer with little interest in formal mathematics, I think it is enough to describe the relevant properties of the underlying mathematics without diving into its theoretical foundations or intricate proofs. I will therefore focus on an intuitive overview. If you want to explore the mathematics further, Wikipedia and other references are good places to start.

Wikipedia describes RSA and ECC as follows:

> The RSA (Rivest–Shamir–Adleman) cryptosystem is a family of one of the oldest public-key cryptosystems, widely used for secure data transmission. The initialism "RSA" comes from the surnames of Ron Rivest, Adi Shamir and Leonard Adleman, who publicly described the algorithm in 1977. An equivalent system was developed secretly in 1973 at Government Communications Headquarters (GCHQ), the British signals intelligence agency, by the English mathematician Clifford Cocks. That system was declassified in 1997.
>
> Elliptic curve cryptography (ECC) is an approach to public-key cryptography based on the algebraic structure of elliptic curves over finite fields. ECC allows smaller keys to provide equivalent security, compared to cryptosystems based on modular exponentiation in finite fields, such as the RSA cryptosystem and ElGamal cryptosystem.

To be honest, these definitions can seem impenetrable to developers without a background in cryptography or cybersecurity. With a little preliminary context, however, we can make them more intuitive.

At their core, modern public-key cryptographic algorithms rely on mathematical problems believed to be computationally hard to invert. RSA, for example, exploits the gap between **large integer multiplication** (easy) and **prime factorisation** (hard), while ECC exploits the gap between **scalar multiplication** (easy) and the **elliptic-curve discrete logarithm problem** (hard).

## RSA cryptography

RSA is a traditional public-key cryptographic algorithm based on an asymmetric difficulty: **large integer multiplication** is easy, while **prime factorisation** is hard.

Before we start, we should get to know some concepts and theorems.

Euler's totient function is defined as $\varphi(n) = \text{card}(\set{ x \in \Z^+ | x \le n, \gcd(x, n) = 1})$. Intuitively, $\varphi(n)$ counts the positive integers up to $n$ that are relatively prime to $n$. For example, 1, 2, 4, 5, 7, and 8 are all relatively prime to 9, so $\varphi(9) = 6$. For a prime integer $n$, all positive integers less than $n$ are relatively prime to $n$, so $\varphi(n) = n - 1$.

So it's not hard to figure out that for two different primes $p$ and $q$, $\varphi(pq) = (p - 1)(q - 1)$. There are $pq - 1$ positive integers less than $pq$, and the only ones not relatively prime to $pq$ are the multiples of $p$ or $q$: the multiples of $q$ are $\set{q, 2q, 3q, \dots, (p - 1)q}$, which gives $p - 1$ numbers, and the multiples of $p$ give $q - 1$ numbers. So, for two different primes $p$ and $q$:

$$
\begin{aligned}
    \varphi(pq) =& (pq - 1) - (p - 1) - (q - 1) \\
    =& pq - p - q + 1 \\
    =& (p - 1)(q - 1)
\end{aligned}
$$

Now we come to Euler's theorem. For positive integers $a$ and $n$ with $\gcd(a, n) = 1$, we have:

$$
a^{\varphi(n)} \equiv 1 \mod n
$$

Then we can generate a public key and a private key. First, we should choose two different, very large primes $p$ and $q$ and define $n = pq$. Obviously, according to the discussion above, $\varphi(n) = (p - 1)(q - 1)$. Then choose an integer $e$ satisfying $1 < e < \varphi(n)$ and $\gcd(e, \varphi(n)) = 1$, and find $d$ satisfying $ed \equiv 1 \mod \varphi(n)$. We then have the **public key** $(n, e)$ and the **private key** $(n, d)$.

Next, for any $m$ satisfying $0 \le m < n$:

$$
\begin{aligned}
    &c = m^e \mod n \\
    &m = c^d \mod n
\end{aligned}
$$

So we can encrypt $m$ with the public key $(n, e)$, and only those who have the private key $(n, d)$ can decrypt it.

I assume proving this theorem in the blog would be boring, just like mathematics classes in middle school, so I will not prove it on this page. For readers who are interested, I recommend Googling it or asking an LLM chatbot ~~or even LLM agents for rich readers~~.

By the way, if you know the Chinese remainder theorem, there's another way to see why this works. Since $n$ is the product of two distinct primes $p$ and $q$, it suffices to check that decryption gives us back $m$ modulo $p$ and modulo $q$.

## Elliptic curve cryptography

In contrast to RSA, ECC is a more modern public-key cryptographic algorithm that relies on a similar asymmetry.

For a positive real base $a \ne 1$, the logarithm is the inverse of the exponential function. For example, if $a^b = N$, then $\log_a N = b$. Over the real numbers, the exponential and logarithmic functions are smooth and continuous, so they can be evaluated efficiently with **calculus-based** methods such as Taylor series and Newton's method.

Before introducing the elliptic-curve discrete logarithm problem, I should clarify a crucial point: when plotted over the real numbers, elliptic curves (in Weierstrass form, $y^2 = x^3 + ax + b$, or Montgomery form, $By^2 = x^3 + Ax^2 + x$) form **continuous curves**. ECC, however, defines the curve over a **finite field**, where only finitely many coordinate pairs satisfy the equation and the set of points is discrete. Terminology can also be a source of confusion here: computing $S = aG$ from a base point $G$ and an integer $a$ is called scalar multiplication, while recovering $a$ (more precisely, $a$ modulo the order of $G$) from $S$ and $G$ is the discrete logarithm problem.

![Example Elliptic Curves](elliptic_curves.png)

Now we can return to the elliptic-curve discrete logarithm problem. To keep things clear, we need to distinguish three concepts: **point addition**, **scalar multiplication**, and the **discrete logarithm**. Point addition is at the heart of ECC. In the geometric picture over the real numbers, adding two distinct points $P$ and $Q$ means drawing the line through them, finding its third intersection with the curve, and reflecting that point across the $x$-axis. Special cases—such as doubling a point with a tangent or adding opposite points to obtain the point at infinity—are handled by the same algebraic rules, which extend directly to finite fields. Analogous to ordinary multiplication, scalar multiplication is repeated point addition: for a non-negative integer $k$, $kP$ is the sum of $k$ copies of the base point $P$, with $0P$ defined as the point at infinity. Finally, the discrete logarithm problem reverses this process: given $P$ and $S = kP$, recover $k$ modulo the order of $P$.

Scalar multiplication and the discrete logarithm have **very different computational complexities**. The double-and-add algorithm can compute $kP$ in $O(\log k)$ point operations, whereas recovering $k$ from $P$ and $kP$ is notoriously difficult. Over a finite field, the points no longer form a continuous curve; when plotted for illustration, they look like a seemingly random scatter rather than a smooth graph. Without that continuity, calculus offers no way to "trace back" the path. For well-chosen curves, no known classical shortcut improves significantly on general-purpose attacks: solving the discrete logarithm takes about $\sqrt{n}$ group operations for a group of order $n$, which is still exponential in the key size.

For scalar multiplication $Q = dG$, $G$ is defined by the ECC implementation, so we just focus on $d$ and $Q$. It's not hard to figure out that it's easy to compute $Q$ from $d$, but difficult to compute $d$ from $Q$, so $d$ is the **private key**, and $Q$ is the **public key**.

Then we can move on to data encryption and decryption after learning the principles of ECC. For example, Alice wants to send a message $M$ to Bob using elliptic-curve ElGamal encryption. Here $M$ must first be encoded as a point on the curve. With Bob's public key $Q$ and a fresh random integer $k$, she computes:

$$
\begin{aligned}
    &C_1 = kG \\
    &C_2 = M + kQ
\end{aligned}
$$

Then Bob can recover it with his private key $d$:

$$
M = C_2 - dC_1
$$

Because

$$
\begin{aligned}
    C_2 - dC_1 &= M + kQ - dkG \\
    &= M + kQ - k(dG) \\
    &= M + kQ - kQ \\
    &= M
\end{aligned}
$$

## Signing and authentication

Now that I've introduced RSA and ECC and shown how to encrypt some data with them, let's come to **signing** and **authentication**.

With public-key encryption, you encrypt a message with the receiver's public key so that only someone with the corresponding private key can read it. Signing does something different. You sign a message with your private key, and anyone with access to your public key can verify the signature and check that the message hasn't been altered.

Digital signatures are also useful for authentication. Suppose Alice (the **verifier**) wants to authenticate Bob (the **claimant** or **prover**). She can send Bob a fresh, unpredictable challenge and ask him to sign it with his private key. She then verifies the signature using his authenticated public key. This is called **signature-based challenge-response authentication**.

For RSA, the exponents we used for encryption and decryption switch roles. Let's call the encoded message $h$ and the signature $s$. We sign with the private exponent $d$ and verify with the public exponent $e$:

$$
\begin{aligned}
    s &= h^d \mod n \\
    h' &= s^e \mod n
\end{aligned}
$$

The verifier then checks whether $h'$ is a valid encoding of the message. In practice, a signature scheme such as RSA-PSS uses a hash of the message and a random salt to construct this encoding.

There are several ways to sign messages with ECC, including ECDSA and Schnorr signatures. The maths is a bit more complicated, so I'd rather leave it out of this post. I think RSA already gives us a good intuition for how signing works.

## Key exchange (KEX)

Although we've seen how to encrypt a message using RSA or ECC, public-key encryption is much slower than symmetric encryption. There's also a limit to how much data we can encrypt in one go (usually less than 1 KiB). So we usually encrypt the message itself with a symmetric cipher such as AES or ChaCha20.

With public-key cryptography, you can share your public key with everyone because it's hard to derive your private key from it. With symmetric encryption, there's **no public key**. Anyone with the secret key can decrypt the message. So how do Alice and Bob get the same secret key in the first place?

We can combine the advantages of both approaches. Alice and Bob can use **public-key cryptography** to establish a shared secret, then derive keys from it for **symmetric encryption**.

With **key transport**, one party chooses the secret and sends it to the other in encrypted form. For example, in TLS 1.2 with RSA key transport, the client encrypts a premaster secret with the server's RSA public key, and the server decrypts it with its private key. TLS 1.3 dropped RSA key transport.

With **key agreement**, both parties contribute to the shared secret. A classic example is **elliptic-curve Diffie–Hellman (ECDH)**. Suppose Alice and Bob each choose a random private key, $a$ and $b$, respectively. Using the same base point $G$ on the elliptic curve, they derive their public keys $aG$ and $bG$ and send them to each other. Now Alice has her private key $a$ and Bob's public key $bG$, while Bob has his private key $b$ and Alice's public key $aG$. Each multiplies the other person's public key by their own private key. They both arrive at the same point: $a(bG) = abG = b(aG)$. They can then use the $x$-coordinate of this point as a shared secret from which to derive their encryption keys.

## For readers who are good at mathematics

**That said, the discussion above is only my intuitive perspective on RSA and ECC. If you are interested in the rigorous mathematical foundations, I recommend consulting a specialised cryptography textbook or Wikipedia.**
