sig A { r, s: set A }
pred wideLeft { all a:one A, b:set a.r, c:lone b.r, d:set c.r, e:lone d.r, f:set e.r, g:one f.r |
  g.s=a and some b and some c and some d and some e and some f }
pred wideRight { all a:one A, b:set a.r, c:lone b.r, d:set c.r, e:lone d.r, f:set e.r, g:set f.r |
  g.s=b and some b and some c and some d and some e and some f }
pred smallLeft { all a:one A, b:one a.r, c:one b.r | c.s=a and some b }
pred smallRight { all a:set A, b:set a.r, c:set b.r | c.s=a and some b }
pred rangeLeft { all a:one A, b:one a.r, c:one b.r | c.s=a and some b }
pred rangeRight { all a:set A, b:set a.r, c:set b.s | c.s=a and some b }
pred multiLeft { always (some a:A | a in a.r) }
pred multiRight { eventually (some a:A | a in a.s) }
