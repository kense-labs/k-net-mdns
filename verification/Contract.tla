---- MODULE Contract ----
\* sync: ff7ee00f209ebf044f221cca25c4e107f447dfa2
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ff7ee00
\* anchor accepted: verification/model.k:5@ff7ee00
\* anchor post: verification/model.k:5@ff7ee00
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,10}
Observed == {1,10}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ff7ee00
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
