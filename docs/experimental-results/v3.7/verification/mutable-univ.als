var sig A {}

pred lhs { A' in univ }
pred rhs { no none }

assert same { lhs iff rhs }
check same for 3 but 1..3 steps
