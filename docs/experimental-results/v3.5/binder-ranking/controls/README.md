# Synthetic sensitivity controls

All eight predicates are in `binder.als`. Each case uses its name with the suffixes `Left` and `Right`, for example `wideLeft` and `wideRight`. Forward selects the left predicate as the source and the right predicate as the target. Reverse swaps them. Each production JAR parsed and prepared the actual module, inspected each view, and computed both integer scores.

The tab-separated columns in `v45.tsv` and `v46.tsv` are case, direction, Fast production version, original phase count, original flat width, original dependency flag, Fast comparison phase count, comparison flat width, comparison dependency flag, certified phase count, certified flat width, certified dependency flag, candidate flag, actual `admits` result, actual `admitsChangedRanges` result, Fast score, and Certified score. A width of −1 marks multiple phases and the corresponding dependency flag is unused.

- `wide` has seven source-dependent binders and edits one multiplicity and one body reference. The filter selects this pair; v45 scores it 4 and 10, while v46 scores it 2 and 2.
- `small` changes all three binder multiplicities uniformly without editing their dependent domains. Both versions reject positional admission and score it 3 in both engines.
- `range` changes all three binder multiplicities and one dependent domain. Both versions admit the changed range and score it 4 in both engines.
- `multi` has two temporal phases. Both versions score it 2 in both engines.
