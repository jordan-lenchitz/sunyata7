SUN7FUZZ ; śūnyatā7 deterministic pure-mumps hl7 v2 property fuzzer
 ; default 888 messages for the eightfold path
 ;
 Q
 ;
RUN(COUNT,SEED,QUIET) ; fuzz COUNT messages from deterministic SEED
 N I,L1,M1,L2,M2,L3,M3,D2,WIRE,FR,UW,L4,M4,ACK,AM,MT,AC,FAIL,MSG
 S COUNT=+$G(COUNT) I COUNT<1 S COUNT=888
 S SEED=+$G(SEED) I SEED<1 S SEED=108
 S QUIET=+$G(QUIET)
 S FAIL=0
 I 'QUIET U $P:(NOWRAP) W "śūnyatā7 fuzzer: ",COUNT," messages (seed=",SEED,", chset=",$ZCHSET,")",!
 ;
 F I=1:1:COUNT D  Q:FAIL
 . D GENMSG(.SEED,.L1)
 . D PARSE^SUN7PARSE(.L1,.M1)
 . ; property 1: PARSE -> EMIT -> PARSE invariance
 . D EMIT^SUN7EMIT(.M1,.L2)
 . D PARSE^SUN7PARSE(.L2,.M2)
 . S MSG=$$CMPMSG(.M1,.M2)
 . I MSG'="" S FAIL=1 D REPORT(I,SEED,"roundtrip",MSG,.L1,.L2) Q
 . ; property 2: interdependent redelimit invariance (every 4th message)
 . I (I#4)=0 D  Q:FAIL
 . . D PICKWORLD($$RAND(.SEED,5),.D2)
 . . D EMIT^SUN7EMIT(.M1,.L3,.D2)
 . . D PARSE^SUN7PARSE(.L3,.M3)
 . . S MSG=$$CMPSEM(.M1,.M3)
 . . I MSG'="" S FAIL=1 D REPORT(I,SEED,"redelimit",MSG,.L1,.L3)
 . ; property 3: MLLP wrap/unwrap invariance (every 8th message)
 . I (I#8)=0 D  Q:FAIL
 . . S WIRE=$$LINES2WIRE^SUN7MLLP(.L1)
 . . S FR=$$WRAP^SUN7MLLP(WIRE)
 . . S UW=$$UNWRAP^SUN7MLLP(FR)
 . . D WIRE2LINES^SUN7MLLP(UW,.L4)
 . . D PARSE^SUN7PARSE(.L4,.M4)
 . . S MSG=$$CMPMSG(.M1,.M4)
 . . I MSG'="" S FAIL=1 D REPORT(I,SEED,"mllp",MSG,.L1,.L4) Q
 . . ; property 4: ADT crash fuzzing (never crashes, always returns valid ACK/ADR)
 . . K ACK,AM
 . . D HANDLE^SUN7ADT(.L1,.ACK)
 . . D PARSE^SUN7PARSE(.ACK,.AM)
 . . S MT=$$FIELD^SUN7PARSE(.AM,"MSH",9,1),AC=$$FIELD^SUN7PARSE(.AM,"MSA",1)
 . . I ((MT'="ACK")&(MT'="ADR"))!((AC'="AA")&(AC'="AE")&(AC'="AR")) S FAIL=1 D REPORT(I,SEED,"adt","invalid reply "_MT_"/"_AC,.L1,.ACK)
 ;
 D RESET^SUN7ADT
 I FAIL S $ZSTATUS="",$ECODE="" ZHALT 1
 I 'QUIET W "  ok  all ",COUNT," fuzzed messages passed (roundtrip, redelimit, mllp, adt)",!
 Q 1
 ;
RAND(SEED,MAX) ; deterministic LCG returning 1..MAX
 S SEED=((SEED*1103515245)+12345)#2147483648
 Q ((SEED\65536)#MAX)+1
 ;
PICKWORLD(W,D) ; select one of 5 ascii/utf-8 delimiter worlds
 K D
 I W=1 S D("F")="|",D("C")="^",D("R")="~",D("E")="\",D("S")="&",D("T")="" Q
 I W=2 S D("F")="|",D("C")="☸",D("R")="~",D("E")="\",D("S")="&",D("T")="" Q
 I W=3 S D("F")="│",D("C")="☸",D("R")="〜",D("E")="╲",D("S")="＆",D("T")="" Q
 I W=4 S D("F")="!",D("C")="@",D("R")="#",D("E")="%",D("S")=":",D("T")="" Q
 S D("F")="║",D("C")="🪷",D("R")="≈",D("E")="╱",D("S")="⊕",D("T")=""
 Q
 ;
GENMSG(SEED,LINES) ; generate a random valid HL7 v2 message
 N D,F,ENC,NSEGS,SI,SEG,NF,FI,LINE,FSTR
 K LINES
 D PICKWORLD($$RAND(.SEED,5),.D)
 S F=D("F")
 S ENC=D("C")_D("R")_D("E")_D("S")
 S LINES(1)="MSH"_F_ENC_F_"śūnyatā7"_F_"FUZZ"_F_"SANGHA"_F_"NOW"_F_"20261216"_F_F_"ADT"_D("C")_"A08"_F_SEED_F_"P"_F_"2.5.1"_F_F_F_F_F_F_"UNICODE UTF-8"
 S NSEGS=$$RAND(.SEED,5)+1
 F SI=2:1:NSEGS D
 . S SEG=$P("PID,PV1,OBX,NTE,ZKO,MRG",",",$$RAND(.SEED,6))
 . S NF=$$RAND(.SEED,10)
 . S LINE=SEG
 . F FI=1:1:NF D
 . . S FSTR=$$GENFLD(.SEED,.D)
 . . S LINE=LINE_F_FSTR
 . S LINES(SI)=LINE
 S LINES=NSEGS
 Q
 ;
GENFLD(SEED,D) ; generate open, released, or arisen structured field
 N KIND,NR,RI,NC,CI,NS,SUBI,OUT,RSTR,CSTR,SSTR
 S KIND=$$RAND(.SEED,10)
 I KIND'>2 Q ""
 I KIND=3 Q """"""
 S NR=$$RAND(.SEED,3)
 S OUT=""
 F RI=1:1:NR D
 . S NC=$$RAND(.SEED,3)
 . S RSTR=""
 . F CI=1:1:NC D
 . . S NS=$S($$RAND(.SEED,4)=1:2,1:1)
 . . I NS=1 S CSTR=$$GENATOM(.SEED,.D)
 . . E  D
 . . . S CSTR=""
 . . . F SUBI=1:1:NS S CSTR=CSTR_$S(SUBI>1:D("S"),1:"")_$$GENATOM(.SEED,.D)
 . . S RSTR=RSTR_$S(CI>1:D("C"),1:"")_CSTR
 . S OUT=OUT_$S(RI>1:D("R"),1:"")_RSTR
 Q OUT
 ;
GENATOM(SEED,D) ; generate an escaped utf-8/ascii/boundary atom
 N PICK,RAW
 S PICK=$$RAND(.SEED,20)
 I PICK=1 Q ""
 I PICK=2 Q "śūnyatā"
 I PICK=3 Q "pratītyasamutpāda"
 I PICK=4 Q "catuṣkoṭi"
 I PICK=5 Q "शून्यता"
 I PICK=6 Q "རྟེན་འབྲེལ"
 I PICK=7 Q "縁起"
 I PICK=8 Q "無我"
 I PICK=9 Q "相即"
 I PICK=10 Q $$ESC^SUN7PARSE("☸🪷🔔",.D)
 I PICK=11 Q "شالوم"
 I PICK=12 Q "CLOUD"
 I PICK=13 Q "108"
 I PICK=14 Q $$ESC^SUN7PARSE("a"_D("F")_"b",.D)
 I PICK=15 Q $$ESC^SUN7PARSE("c"_D("C")_"d",.D)
 I PICK=16 Q $$ESC^SUN7PARSE("e"_D("R")_"f",.D)
 I PICK=17 Q $$ESC^SUN7PARSE("g"_D("E")_"h",.D)
 I PICK=18 Q $$ESC^SUN7PARSE("i"_D("S")_"j",.D)
 I PICK=19 Q $$ESC^SUN7PARSE("mix"_D("F")_D("C")_D("E")_$C(10)_"end",.D)
 S RAW="tok"_$$RAND(.SEED,999)
 Q $$ESC^SUN7PARSE(RAW,.D)
 ;
CMPMSG(M1,M2) ; exact comparison of segment count, states, and top/component values
 N SI,MAXF,FI,S1,S2,NR1,NR2,RI,CI,MAXC
 I $G(M1("COUNT"))'=$G(M2("COUNT")) Q "segment count mismatch"
 F SI=1:1:$G(M1("COUNT")) D  Q:$G(ERR)'=""
 . N ERR
 . I $G(M1("SEG",SI))'=$G(M2("SEG",SI)) S ERR="seg "_SI_" name mismatch" Q
 . S MAXF=+$G(M1("SEG",SI,"MAXF"))
 . I MAXF'=+$G(M2("SEG",SI,"MAXF")) S ERR="seg "_SI_" maxf mismatch" Q
 . F FI=1:1:MAXF D  Q:$G(ERR)'=""
 . . S S1=$G(M1("SEG",SI,FI,"STATE")),S2=$G(M2("SEG",SI,FI,"STATE"))
 . . I S1'=S2 S ERR="seg "_SI_"-"_FI_" state "_S1_" vs "_S2 Q
 . . I S1="A",$G(M1("SEG",SI,FI))'=$G(M2("SEG",SI,FI)) S ERR="seg "_SI_"-"_FI_" val mismatch" Q
 . . S NR1=+$G(M1("SEG",SI,FI,"REPS")),NR2=+$G(M2("SEG",SI,FI,"REPS"))
 . . I NR1'=NR2 S ERR="seg "_SI_"-"_FI_" reps mismatch" Q
 . . F RI=1:1:NR1 D  Q:$G(ERR)'=""
 . . . S CI=0
 . . . F  S CI=$O(M1("SEG",SI,FI,"R",RI,CI)) Q:'CI  D  Q:$G(ERR)'=""
 . . . . I $G(M1("SEG",SI,FI,"R",RI,CI))'=$G(M2("SEG",SI,FI,"R",RI,CI)) S ERR="seg "_SI_"-"_FI_"."_RI_"."_CI_" comp mismatch"
 . I $G(ERR)'="" S M1("ERR")=ERR
 I $D(M1("ERR")) N E S E=M1("ERR") K M1("ERR") Q E
 Q ""
 ;
CMPSEM(M1,M2) ; semantic comparison across different delimiter worlds (skips MSH-1/2)
 N SI,MAXF,FI,S1,S2,NR1,NR2,RI,CI,SUBI,ERR
 S ERR=""
 I $G(M1("COUNT"))'=$G(M2("COUNT")) Q "segment count mismatch"
 F SI=1:1:$G(M1("COUNT")) D  Q:ERR'=""
 . I $G(M1("SEG",SI))'=$G(M2("SEG",SI)) S ERR="seg "_SI_" name mismatch" Q
 . S MAXF=+$G(M1("SEG",SI,"MAXF"))
 . F FI=1:1:MAXF D  Q:ERR'=""
 . . I ($G(M1("SEG",SI))="MSH")&((FI=1)!(FI=2)) Q
 . . S S1=$G(M1("SEG",SI,FI,"STATE")),S2=$G(M2("SEG",SI,FI,"STATE"))
 . . I S1'=S2 S ERR="seg "_SI_"-"_FI_" state "_S1_" vs "_S2 Q
 . . Q:S1'="A"
 . . S NR1=+$G(M1("SEG",SI,FI,"REPS")),NR2=+$G(M2("SEG",SI,FI,"REPS"))
 . . I NR1'=NR2 S ERR="seg "_SI_"-"_FI_" reps "_NR1_" vs "_NR2 Q
 . . F RI=1:1:NR1 D  Q:ERR'=""
 . . . S CI=0
 . . . F  S CI=$O(M1("SEG",SI,FI,"R",RI,CI)) Q:'CI  D  Q:ERR'=""
 . . . . I $O(M1("SEG",SI,FI,"R",RI,CI,0)) D  Q
 . . . . . S SUBI=0
 . . . . . F  S SUBI=$O(M1("SEG",SI,FI,"R",RI,CI,SUBI)) Q:'SUBI  D  Q:ERR'=""
 . . . . . . I $G(M1("SEG",SI,FI,"R",RI,CI,SUBI))'=$G(M2("SEG",SI,FI,"R",RI,CI,SUBI)) S ERR="seg "_SI_"-"_FI_"."_RI_"."_CI_"."_SUBI_" sub mismatch"
 . . . . I $G(M1("SEG",SI,FI,"R",RI,CI))'=$G(M2("SEG",SI,FI,"R",RI,CI)) S ERR="seg "_SI_"-"_FI_"."_RI_"."_CI_" comp mismatch"
 Q ERR
 ;
REPORT(I,SEED,KIND,MSG,L1,L2) ; print diagnostic for failing fuzz case
 N K
 W "  FAIL fuzz #",I," (seed=",SEED," kind=",KIND,"): ",MSG,!
 W "    in:",!
 F K=1:1:$G(L1) W "      ",L1(K),!
 W "    out:",!
 F K=1:1:$G(L2) W "      ",L2(K),!
 Q
