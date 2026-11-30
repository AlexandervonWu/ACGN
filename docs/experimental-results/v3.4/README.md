# CanDis v3.4 experiment evidence

The full-corpus study measured source revision `9fadcfbc`. The published report, original commands, data ledgers and verifier are preserved together at `9551f35d`. The [original report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) includes the 1,894,168 ordered native ranking replays and instructions for checking their evidence.

The [machine-readable results](headlines.json) are a byte-for-byte copy from that publication. The [v3.4 release](https://github.com/AlexandervonWu/ACGN/releases/tag/v3.4) distributes the paper, results archive, and measured experiment JAR selected with `ACGN_PIPELINE=v3.4`.

<a id="measured-results"></a>

## Measured results · v3.4

- **Student–oracle comparisons.** Both implementations gave structural distance zero to 5,137 of 19,212 correct pairs with different syntax trees. These include all 2,228 pairs recognized by the original Slotted e-graph. All 42,386 incorrect pairs had positive distance. [Student–oracle results](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md#natural-and-controlled-results)
- **Repair ranking.** The two implementations agreed on all 1,894,168 ordered native ranking replays. Across 181 pools of correct references, they found 19,271 structural zero-distance pairs. [Native replay report](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/independent/native/README.md) · [Reference-pool counts](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/correct-pools.csv)
- **Synthetic runtime.** With 300 seconds per predicate, typed slots completed 530 of 540 predicates and untyped slots completed 442. On the 442 both completed, the ratio of untyped to typed median time was 25.57× for the engine and 4.89× end to end. [Synthetic timing summary](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/synthetic/summary.md)

The published five-stage study also measured slot typing on the natural corpus and synthetic grid. [Measured source](https://github.com/AlexandervonWu/ACGN/tree/9fadcfbc974813d947cd1a4991b407d6d638116e) · [Results, measurements and checksums](https://github.com/AlexandervonWu/ACGN/blob/9551f35d0f011ef1ac2c6382eaf32574d1322ff8/docs/experimental-results/v3.4/README.md) · [Paper (PDF)](https://github.com/AlexandervonWu/ACGN/releases/download/v3.4/paper-v3.4.pdf)
