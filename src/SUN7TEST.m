SUN7TEST ; śūnyatā7 pure-mumps test suite
 ; zero external test runners, runs directly in yottadb
 ;
RUN ; execute full test suite (unit + utf-8 stress + edges + live mllp + monks)
 N PASS,FAIL
 U $P:(NOWRAP)
 S PASS=0,FAIL=0
 W "śūnyatā7 test suite (chset=",$ZCHSET,")",!
 D RUNUNIT(.PASS,.FAIL)
 D RUNNET(.PASS,.FAIL)
 W !,"results: ",PASS," passed, ",FAIL," failed",!
 I FAIL>0 S $ZSTATUS="",$ECODE="" ZHALT 1
 Q
 ;
UNIT ; execute non-socket tests only
 N PASS,FAIL
 U $P:(NOWRAP)
 S PASS=0,FAIL=0
 W "śūnyatā7 unit + stress suite (chset=",$ZCHSET,")",!
 D RUNUNIT(.PASS,.FAIL)
 W !,"results: ",PASS," passed, ",FAIL," failed",!
 I FAIL>0 S $ZSTATUS="",$ECODE="" ZHALT 1
 Q
 ;
NET ; execute live loopback mllp + two-monks tests only
 N PASS,FAIL
 U $P:(NOWRAP)
 S PASS=0,FAIL=0
 W "śūnyatā7 mllp + monks suite (chset=",$ZCHSET,")",!
 D RUNNET(.PASS,.FAIL)
 W !,"results: ",PASS," passed, ",FAIL," failed",!
 I FAIL>0 S $ZSTATUS="",$ECODE="" ZHALT 1
 Q
 ;
RUNUNIT(PASS,FAIL) ; run tests T1..T16, T19..T20
 N % S %=$$REMOVE^SUN7TRIG(1)
 D T1(.PASS,.FAIL)
 D T2(.PASS,.FAIL)
 D T3(.PASS,.FAIL)
 D T4(.PASS,.FAIL)
 D T5(.PASS,.FAIL)
 D T6(.PASS,.FAIL)
 D T7(.PASS,.FAIL)
 D T8(.PASS,.FAIL)
 D T9(.PASS,.FAIL)
 D T10(.PASS,.FAIL)
 D T11(.PASS,.FAIL)
 D T12(.PASS,.FAIL)
 D T13(.PASS,.FAIL)
 D T14(.PASS,.FAIL)
 D T15(.PASS,.FAIL)
 D T16(.PASS,.FAIL)
 D T19(.PASS,.FAIL)
 D T20(.PASS,.FAIL)
 Q
 ;
RUNNET(PASS,FAIL) ; run live tcp socket tests T17..T18
 D T17(.PASS,.FAIL)
 D T18(.PASS,.FAIL)
 Q
 ;
EQ(NAME,GOT,WANT,PASS,FAIL) ; assert equality
 I GOT=WANT S PASS=PASS+1 W "  ok  ",NAME,! Q
 S FAIL=FAIL+1
 W "  FAIL ",NAME,!
 W "    want: [",WANT,"]",!
 W "    got:  [",GOT,"]",!
 Q
 ;
T1(PASS,FAIL) ; msh-1/msh-2 off-by-one indexing and utf-8 header
 N L,M
 S L(1)="MSH|^~\&|śūnyatā7|OPENNESS|SANGHA|NOW|20261216180000||ADT^A01|42|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||108^^^SANGHA^MR||NAGARJUNA^MIDDLE||19700101|U"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("msh count",M("COUNT"),2,.PASS,.FAIL)
 D EQ("msh-1 field sep",$$FIELD^SUN7PARSE(.M,"MSH",1),"|",.PASS,.FAIL)
 D EQ("msh-2 encoding chars",$$FIELD^SUN7PARSE(.M,"MSH",2),"^~\&",.PASS,.FAIL)
 D EQ("msh-3 utf-8 sending app",$$FIELD^SUN7PARSE(.M,"MSH",3),"śūnyatā7",.PASS,.FAIL)
 D EQ("msh-9.1 msg type",$$FIELD^SUN7PARSE(.M,"MSH",9,1),"ADT",.PASS,.FAIL)
 D EQ("msh-9.2 event",$$FIELD^SUN7PARSE(.M,"MSH",9,2),"A01",.PASS,.FAIL)
 D EQ("msh-18 charset",$$FIELD^SUN7PARSE(.M,"MSH",18),"UNICODE UTF-8",.PASS,.FAIL)
 D EQ("pid-3.1 mrn",$$FIELD^SUN7PARSE(.M,"PID",3,1),"108",.PASS,.FAIL)
 D EQ("pid-5.2 given",$$FIELD^SUN7PARSE(.M,"PID",5,2),"MIDDLE",.PASS,.FAIL)
 Q
 ;
T2(PASS,FAIL) ; threefold openness states (A arisen, O open, R released)
 N L,M
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A08|1|P|2.5.1"
 S L(2)="PID|1||108||CLOUD^MORNING||""""||123 SKY RD"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("pid-5 arisen",$$FSTATE^SUN7PARSE(.M,"PID",5),"A",.PASS,.FAIL)
 D EQ("pid-6 open",$$FSTATE^SUN7PARSE(.M,"PID",6),"O",.PASS,.FAIL)
 D EQ("pid-7 released",$$FSTATE^SUN7PARSE(.M,"PID",7),"R",.PASS,.FAIL)
 D EQ("pid-8 open",$$FSTATE^SUN7PARSE(.M,"PID",8),"O",.PASS,.FAIL)
 D EQ("pid-9 arisen",$$FSTATE^SUN7PARSE(.M,"PID",9),"A",.PASS,.FAIL)
 Q
 ;
T3(PASS,FAIL) ; escape sequences and round-trip emit
 N L,M,OUT
 S L(1)="MSH|^~\&|śūnyatā7|OPENNESS|SANGHA|NOW|20261216||ORU^R01|7|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="NTE|1|L|pipe\F\hat\S\tilde\R\slash\E\amp\T\done"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("unescaped nte-3",$$FIELD^SUN7PARSE(.M,"NTE",3),"pipe|hat^tilde~slash\amp&done",.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("roundtrip msh",OUT(1),L(1),.PASS,.FAIL)
 D EQ("roundtrip nte",OUT(2),L(2),.PASS,.FAIL)
 Q
 ;
T4(PASS,FAIL) ; interdependent custom utf-8 delimiters and redelimit
 N L,M,OUT,M2
 S L(1)="MSH|☸~\&|śūnyatā7|OPENNESS|SANGHA|NOW|20261216||ADT☸A01|9|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||108☸☸☸SANGHA☸MR||LOTUS☸POND~WATER☸MOON"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("utf-8 comp delim",M("DELIM","C"),"☸",.PASS,.FAIL)
 D EQ("utf-8 msh-9.2",$$FIELD^SUN7PARSE(.M,"MSH",9,2),"A01",.PASS,.FAIL)
 D EQ("utf-8 rep 2 comp 2",$$FIELD^SUN7PARSE(.M,"PID",5,2,2),"MOON",.PASS,.FAIL)
 D REDELIM^SUN7EMIT(.L,"^",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M2)
 D EQ("redelim preserves msh-9.2",$$FIELD^SUN7PARSE(.M2,"MSH",9,2),"A01",.PASS,.FAIL)
 D EQ("redelim preserves rep 2 comp 1",$$FIELD^SUN7PARSE(.M2,"PID",5,1,2),"WATER",.PASS,.FAIL)
 Q
 ;
T5(PASS,FAIL) ; mumps $DATA fourfold relation (catuskoti: 0, 1, 10, 11)
 N X
 K X
 S X("LEAF")="form"
 S X("OPEN","CHILD")="relation"
 S X("WOVEN")="here"
 S X("WOVEN","CHILD")="also"
 D EQ("tetra 0",$$TETRA^SUN7PARSE($D(X("NONE"))),"unarisen",.PASS,.FAIL)
 D EQ("tetra 1",$$TETRA^SUN7PARSE($D(X("LEAF"))),"leaf",.PASS,.FAIL)
 D EQ("tetra 10",$$TETRA^SUN7PARSE($D(X("OPEN"))),"interbeing",.PASS,.FAIL)
 D EQ("tetra 11",$$TETRA^SUN7PARSE($D(X("WOVEN"))),"woven",.PASS,.FAIL)
 Q
 ;
T6(PASS,FAIL) ; adt A01 admit and A08 impermanence (open keeps, "" releases)
 N L,ACK,AM
 D RESET^SUN7ADT
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|100|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||108^^^WARD^MR||RIVER^STILL||19800101|U|||1 CLOUD LN"
 S L(3)="PV1|1|I|WARD-1^BED-A"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("a01 ack AA",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AA",.PASS,.FAIL)
 D EQ("a01 ack utf-8 msh-18",$$FIELD^SUN7PARSE(.AM,"MSH",18),"UNICODE UTF-8",.PASS,.FAIL)
 D EQ("a01 ack app śūnyatā7",$$FIELD^SUN7PARSE(.AM,"MSH",3),"śūnyatā7",.PASS,.FAIL)
 D EQ("a01 stored name",$G(^SUN7("BEING","108","NAME")),"RIVER^STILL",.PASS,.FAIL)
 D EQ("a01 stored addr",$G(^SUN7("BEING","108","ADDR")),"1 CLOUD LN",.PASS,.FAIL)
 ;
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A08|101|P|2.5.1"
 S L(2)="PID|1||108||||||||"""""
 S L(3)="PV1|1|I|WARD-2^BED-B"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a08 open field kept",$G(^SUN7("BEING","108","NAME")),"RIVER^STILL",.PASS,.FAIL)
 D EQ("a08 released field killed",$D(^SUN7("BEING","108","ADDR")),0,.PASS,.FAIL)
 D EQ("a08 arisen field updated",$G(^SUN7("BEING","108","LOC")),"WARD-2^BED-B",.PASS,.FAIL)
 Q
 ;
T7(PASS,FAIL) ; adt A21/A22 bardo and A17 swap
 N L,ACK
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|102|P|2.5.1"
 S L(2)="PID|1||216^^^WARD^MR||PINE^WIND"
 S L(3)="PV1|1|I|GARDEN^BENCH-1"
 D HANDLE^SUN7ADT(.L,.ACK)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A21|103|P|2.5.1"
 S L(2)="PID|1||108"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a21 bardo status",$G(^SUN7("BEING","108","STATUS")),"BARDO",.PASS,.FAIL)
 D EQ("a21 bed still held",$G(^SUN7("BEING","108","LOC")),"WARD-2^BED-B",.PASS,.FAIL)
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A22|104|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a22 returned",$G(^SUN7("BEING","108","STATUS")),"ACTIVE",.PASS,.FAIL)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A17|105|P|2.5.1"
 S L(2)="PID|1||108"
 S L(3)="PV1|1|I|WARD-2^BED-B"
 S L(4)="PID|2||216"
 S L(5)="PV1|2|I|GARDEN^BENCH-1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a17 108 moved to garden",$G(^SUN7("BEING","108","LOC")),"GARDEN^BENCH-1",.PASS,.FAIL)
 D EQ("a17 216 moved to ward-2",$G(^SUN7("BEING","216","LOC")),"WARD-2^BED-B",.PASS,.FAIL)
 Q
 ;
T8(PASS,FAIL) ; adt A24/A37 interbeing links and A40 advaita merge
 N L,ACK,AM
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A24|106|P|2.5.1"
 S L(2)="PID|1||108"
 S L(3)="PID|2||216"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a24 link 108->216",$G(^SUN7("BEING","108","LINK","216")),1,.PASS,.FAIL)
 D EQ("a24 link 216->108",$G(^SUN7("BEING","216","LINK","108")),1,.PASS,.FAIL)
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A37|107|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a37 unlinked",$D(^SUN7("BEING","108","LINK","216")),0,.PASS,.FAIL)
 S ^SUN7("BEING","216","NOTE",1)="tea is still warm"
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A40|108|P|2.5.1"
 S L(2)="PID|1||108"
 S L(3)="MRG|216"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("a40 ack AA",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AA",.PASS,.FAIL)
 D EQ("a40 prior gone",$D(^SUN7("BEING","216")),0,.PASS,.FAIL)
 D EQ("a40 alias recorded",$G(^SUN7("BEING","108","ALIAS","216")),1,.PASS,.FAIL)
 D EQ("a40 note folded",$G(^SUN7("BEING","108","NOTE",1)),"tea is still warm",.PASS,.FAIL)
 Q
 ;
T9(PASS,FAIL) ; adt A03 discharge, A11 cancel admit, AE/AR errors
 N L,ACK,AM
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A03|109|P|2.5.1"
 S L(2)="PID|1||108"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a03 liberated",$G(^SUN7("BEING","108","STATUS")),"LIBERATED",.PASS,.FAIL)
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A11|110|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a11 removed",$D(^SUN7("BEING","108")),0,.PASS,.FAIL)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|111|P|2.5.1"
 S L(2)="PID|1||||NAMELESS"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("missing mrn AE",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AE",.PASS,.FAIL)
 D EQ("missing mrn ERR loc",$$FIELD^SUN7PARSE(.AM,"ERR",2),"PID^1^3",.PASS,.FAIL)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ORM^O01|112|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unknown type AR",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AR",.PASS,.FAIL)
 Q
 ;
T10(PASS,FAIL) ; merge-all non-dual collapse into mrn 0
 N L,ACK,N
 D RESET^SUN7ADT
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|201|P|2.5.1"
 S L(2)="PID|1||1||ALPHA"
 D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||2||BETA"
 D HANDLE^SUN7ADT(.L,.ACK)
 S N=$$MERGEALL^SUN7ADT()
 D EQ("mergeall count",N,2,.PASS,.FAIL)
 D EQ("mergeall mrn 0 exists",$D(^SUN7("BEING","0")),10,.PASS,.FAIL)
 D EQ("mergeall alias 1",$G(^SUN7("BEING","0","ALIAS","1")),1,.PASS,.FAIL)
 D EQ("mergeall alias 2",$G(^SUN7("BEING","0","ALIAS","2")),1,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T11(PASS,FAIL) ; koan filters: drop pipe and self-observing obx
 N L,OUT,M
 S L(1)="MSH|^~\&|śūnyatā7|OPENNESS|SANGHA|NOW|20261216||ADT^A01|301|P|2.5.1"
 S L(2)="PID|1||108||RIVER^STILL"
 D DROPPIPE^SUN7KOAN(.L,.OUT,"PID")
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("droppipe appends nte",M("SEG",3),"NTE",.PASS,.FAIL)
 D OBXSELF^SUN7KOAN(.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("obxself msg type",$$FIELD^SUN7PARSE(.M,"MSH",9,1),"ORU",.PASS,.FAIL)
 D EQ("obxself first obx is header",$$FIELD^SUN7PARSE(.M,"OBX",5)["SUN7KOAN",1,.PASS,.FAIL)
 Q
 ;
T12(PASS,FAIL) ; utf-8 stress: scripts, astral symbols, combining marks, all-utf-8 delims
 N L,M,OUT,M2,NFD,NFC
 ; all 5 delimiters are multi-byte UTF-8: field=│ comp=☸ rep=〜 esc=╲ sub=＆
 S L(1)="MSH│☸〜╲＆│śūnyatā7│pratītyasamutpāda│शून्यता│རྟེན་འབྲེལ│20261216││ADT☸A01│888│P│2.5.1││││││UNICODE UTF-8"
 S L(2)="PID│1││108☸☸☸縁起☸MR││無我☸相即〜╲S╲🪷🔔☸شالوم││││││a╲F╲b╲S╲c╲R╲d╲E╲e╲T╲f"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("utf8-all field delim",M("DELIM","F"),"│",.PASS,.FAIL)
 D EQ("utf8-all comp delim",M("DELIM","C"),"☸",.PASS,.FAIL)
 D EQ("utf8-all rep delim",M("DELIM","R"),"〜",.PASS,.FAIL)
 D EQ("utf8-all esc delim",M("DELIM","E"),"╲",.PASS,.FAIL)
 D EQ("utf8-all sub delim",M("DELIM","S"),"＆",.PASS,.FAIL)
 D EQ("utf8-all devanagari",$$FIELD^SUN7PARSE(.M,"MSH",5),"शून्यता",.PASS,.FAIL)
 D EQ("utf8-all tibetan",$$FIELD^SUN7PARSE(.M,"MSH",6),"རྟེན་འབྲེལ",.PASS,.FAIL)
 D EQ("utf8-all cjk comp",$$FIELD^SUN7PARSE(.M,"PID",5,2,1),"相即",.PASS,.FAIL)
 D EQ("utf8-all astral rep2",$$FIELD^SUN7PARSE(.M,"PID",5,1,2),"☸🪷🔔",.PASS,.FAIL)
 D EQ("utf8-all rtl rep2",$$FIELD^SUN7PARSE(.M,"PID",5,2,2),"شالوم",.PASS,.FAIL)
 D EQ("utf8-all escapes",$$FIELD^SUN7PARSE(.M,"PID",11),"a│b☸c〜d╲e＆f",.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("utf8-all roundtrip msh",OUT(1),L(1),.PASS,.FAIL)
 D EQ("utf8-all roundtrip pid",OUT(2),L(2),.PASS,.FAIL)
 ; combining mark (NFD s + combining acute $C(769)) vs NFC ś
 S NFD="s"_$C(769)_"unyata"
 S NFC="śunyata"
 K L
 S L(1)="MSH|^~\&|"_NFD_"|"_NFC_"|SANGHA|NOW|20261216||ADT^A01|889|P|2.5.1||||||UNICODE UTF-8"
 D PARSE^SUN7PARSE(.L,.M2)
 D EQ("utf8 combining NFD preserved",$$FIELD^SUN7PARSE(.M2,"MSH",3),NFD,.PASS,.FAIL)
 D EQ("utf8 precomposed NFC preserved",$$FIELD^SUN7PARSE(.M2,"MSH",4),NFC,.PASS,.FAIL)
 Q
 ;
T13(PASS,FAIL) ; boundary and malformed edge cases
 N L,M,OUT,BIG,I,WIDE,REPS,RAW,ACK,AM
 ; 4KB+ single OBX payload
 S BIG="" F I=1:1:128 S BIG=BIG_"śūnyatā7_interdependence_108_"
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ORU^R01|401|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="OBX|1|TX|BIG^1||"_BIG
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("edge 4kb obx preserved",$$FIELD^SUN7PARSE(.M,"OBX",5),BIG,.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("edge 4kb roundtrip",OUT(2),L(2),.PASS,.FAIL)
 ; 55-field wide segment
 S WIDE="ZWD" F I=1:1:55 S WIDE=WIDE_"|F"_I
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|402|P|2.5.1",L(2)=WIDE
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("edge 55-field last",$$FIELD^SUN7PARSE(.M,"ZWD",55),"F55",.PASS,.FAIL)
 ; 25 repetitions
 S REPS="" F I=1:1:25 S REPS=REPS_$S(I>1:"~",1:"")_"R"_I_"^C"_I
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|403|P|2.5.1",L(2)="PID|1||"_REPS
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("edge 25 reps last comp",$$FIELD^SUN7PARSE(.M,"PID",3,2,25),"C25",.PASS,.FAIL)
 ; hex escape, dense escapes, unclosed escape
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ORU^R01|404|P|2.5.1"
 S L(2)="NTE|1|L|\X4142\|\E\F\E\S\E\|unclosed\F"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("edge hex escape",$$FIELD^SUN7PARSE(.M,"NTE",3),"AB",.PASS,.FAIL)
 D EQ("edge dense escape",$$FIELD^SUN7PARSE(.M,"NTE",4),"\F\S\",.PASS,.FAIL)
 D EQ("edge unclosed escape",$$FIELD^SUN7PARSE(.M,"NTE",5),"unclosed\F",.PASS,.FAIL)
 ; CRLF wire parsing + bare segment line
 S RAW="MSH|^~\&|A|B|C|D|20261216||ADT^A01|405|P|2.5.1"_$C(13,10)_"PID"_$C(13,10)
 D PARSEWIRE^SUN7PARSE(RAW,.M)
 D EQ("edge crlf bare seg count",M("COUNT"),2,.PASS,.FAIL)
 D EQ("edge bare pid maxf",M("SEG",2,"MAXF"),0,.PASS,.FAIL)
 ; malformed short MSH and non-MSH first segment
 K L S L(1)="PID|1||999"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("edge non-msh returns AE",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AE",.PASS,.FAIL)
 K L S L(1)="MSH|short"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("edge short msh fallback delim",M("DELIM","F"),"|",.PASS,.FAIL)
 Q
 ;
T14(PASS,FAIL) ; adversarial ADT edges + deprecated QRY^A19 / QRD handler
 N L,ACK,AM,N
 D RESET^SUN7ADT
 ; mergeall when census has no beings
 S N=$$MERGEALL^SUN7ADT()
 D EQ("edge mergeall unarisen",N,0,.PASS,.FAIL)
 D EQ("edge mergeall no ghost 0",$D(^SUN7("BEING","0")),0,.PASS,.FAIL)
 ; admit 1, 2, 3
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|501|P|2.5.1"
 S L(2)="PID|1||1||ONE^FIRST||19700101|U|||1 PATH"
 S L(3)="PV1|1|I|HALL^1"
 D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||2||TWO^SECOND"
 D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||3||THREE^THIRD"
 D HANDLE^SUN7ADT(.L,.ACK)
 ; transitive merge: 3 -> 2, then 2 -> 1
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A40|502|P|2.5.1"
 S L(2)="PID|1||2",L(3)="MRG|3"
 D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||1",L(3)="MRG|2"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("edge transitive resolve 3->1",$$RESOLVE^SUN7ADT("3"),"1",.PASS,.FAIL)
 D EQ("edge transitive alias 3 on 1",$G(^SUN7("BEING","1","ALIAS","3")),1,.PASS,.FAIL)
 ; self-merge, self-swap, self-link
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A40|503|P|2.5.1"
 S L(2)="PID|1||1",L(3)="MRG|1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("edge self-merge AA",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AA",.PASS,.FAIL)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A17|504|P|2.5.1"
 S L(2)="PID|1||1",L(3)="PID|2||1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("edge self-swap AA",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AA",.PASS,.FAIL)
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A24|505|P|2.5.1"
 S L(2)="PID|1||1",L(3)="PID|2||1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("edge self-link no loop",$D(^SUN7("BEING","1","LINK","1")),0,.PASS,.FAIL)
 ; double release "" on already unarisen addr
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A08|506|P|2.5.1"
 S L(2)="PID|1||1||||||||"""""
 D HANDLE^SUN7ADT(.L,.ACK)
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("edge double release safe",$D(^SUN7("BEING","1","ADDR")),0,.PASS,.FAIL)
 ; deprecated QRY^A19 / QRD querying transitive MRN 3 -> resolves to 1, returns BOTH deprecated msg AND PID!
 K L
 S L(1)="MSH|^~\&|LEGACY|SHIP|śūnyatā7|OPENNESS|20261216||QRY^A19|507|P|2.3"
 S L(2)="QRD|20261216|R|I|Q507|||1^RD|3|DEM"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("qrd reply type ADR",$$FIELD^SUN7PARSE(.AM,"MSH",9,1),"ADR",.PASS,.FAIL)
 D EQ("qrd msa AR",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AR",.PASS,.FAIL)
 D EQ("qrd deprecated since 2000",$$FIELD^SUN7PARSE(.AM,"MSA",3)["QRD deprecated since 2000",1,.PASS,.FAIL)
 D EQ("qrd returns resolved PID-3",$$FIELD^SUN7PARSE(.AM,"PID",3,1),"1",.PASS,.FAIL)
 D EQ("qrd returns PID-5 name",$$FIELD^SUN7PARSE(.AM,"PID",5),"ONE^FIRST",.PASS,.FAIL)
 ; QRY on unarisen MRN
 S L(2)="QRD|20261216|R|I|Q508|||9999|DEM"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("qrd unarisen msa AR",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AR",.PASS,.FAIL)
 D EQ("qrd unarisen no PID",$$FIELD^SUN7PARSE(.AM,"PID",3,1),"",.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T15(PASS,FAIL) ; catuskoti $DATA tree explorer (SUN7CAT)
 N OUT,TXT,I
 D RESET^SUN7ADT
 D TREE^SUN7CAT("^SUN7",.OUT)
 D EQ("cat unarisen root",OUT(1)["$D=0 (unarisen)",1,.PASS,.FAIL)
 S ^SUN7="SUCHNESS"
 S ^SUN7("BEING","108","NAME")="CLOUD"
 D TREE^SUN7CAT("^SUN7",.OUT)
 S TXT="" F I=1:1:OUT S TXT=TXT_OUT(I)_" "
 D EQ("cat woven root",TXT["$D=11 (woven)",1,.PASS,.FAIL)
 D EQ("cat interbeing branch",TXT["$D=10 (interbeing)",1,.PASS,.FAIL)
 D EQ("cat leaf node",TXT["$D=1 (leaf)",1,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T16(PASS,FAIL) ; expanded dada koans: drift, dissolve, zcorpse, nest/unnest, verify-self, ZMA
 N L,OUT,OUT2,M,M2,OK,REP
 S L(1)="MSH|^~\&|śūnyatā7|OPENNESS|SANGHA|NOW|20261216||ADT^A01|601|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||108^^^COURTYARD^MR||CLOUD^MORNING~MIST^VALLEY"
 S L(3)="NTE|1|L|kettle whistling"
 ; drift 2 hops -> all-utf-8 world 2
 D DRIFT^SUN7KOAN(.L,.OUT,2)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("koan drift world 2 field delim",M("DELIM","F"),"│",.PASS,.FAIL)
 D EQ("koan drift preserves name",$$FIELD^SUN7PARSE(.M,"PID",5,1,1),"CLOUD",.PASS,.FAIL)
 ; dissolve softens boundaries to spaces
 D DISSOLVE^SUN7KOAN(.L,.OUT)
 D EQ("koan dissolve pid prose",OUT(2)["CLOUD MORNING MIST VALLEY",1,.PASS,.FAIL)
 ; zcorpse appends ZKO, ZDA, ZTE, ZBG, ZZZ + stateful echo
 D RESET^SUN7ADT
 D ZCORPSE^SUN7KOAN(.L,.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("koan zcorpse has ZBG golf",$$FIELD^SUN7PARSE(.M,"ZBG",2),"DR. SMITH IS PLAYING GOLF",.PASS,.FAIL)
 D ZCORPSE^SUN7KOAN(.L,.OUT2)
 D PARSE^SUN7PARSE(.OUT2,.M2)
 D EQ("koan zcorpse echoes prior",$$FIELD^SUN7PARSE(.M2,"ZTE",4)["kettle whistling",1,.PASS,.FAIL)
 ; nest / unnest roundtrip
 D NEST^SUN7KOAN(.L,.OUT)
 D EQ("koan nest starts FHS",$E(OUT(1),1,3),"FHS",.PASS,.FAIL)
 D EQ("koan nest second BHS",$E(OUT(2),1,3),"BHS",.PASS,.FAIL)
 D EQ("koan nest ends FTS",$E(OUT(OUT),1,3),"FTS",.PASS,.FAIL)
 D UNNEST^SUN7KOAN(.OUT,.OUT2)
 D EQ("koan unnest restores count",OUT2,3,.PASS,.FAIL)
 D EQ("koan unnest restores msh",OUT2(1),L(1),.PASS,.FAIL)
 ; verify-self
 S OK=$$VERIFYSELF^SUN7KOAN(.REP)
 D EQ("koan verify-self exact match",OK,1,.PASS,.FAIL)
 ; ZMA math koan (left-to-right non-precedence)
 D ZMATH^SUN7KOAN("1+2*3",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("zma 1+2*3=9",$$FIELD^SUN7PARSE(.M,"ZMA",3),"9",.PASS,.FAIL)
 D EQ("zma 10-2*4=32",$$EVALM^SUN7KOAN("10-2*4"),"32",.PASS,.FAIL)
 D EQ("zma divzero -> MU",$$EVALM^SUN7KOAN("1/0"),"MU",.PASS,.FAIL)
 D EQ("zma reject alpha -> MU",$$EVALM^SUN7KOAN("1+$J"),"MU",.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T17(PASS,FAIL) ; live loopback TCP MLLP socket integration test
 N PORT,OK,L,RESP,M
 S PORT=12575
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,3,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 D EQ("mllp server bound loopback",OK,1,.PASS,.FAIL)
 Q:'OK
 ; 1. A01 admit over TCP MLLP
 S L(1)="MSH|^~\&|MLLP|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|701|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||701^^^CLI^MR||BELL^STRIKE||19700101|U|||7 TEMPLE RD"
 S L(3)="PV1|1|I|BELL-TOWER^1"
 S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 D PARSE^SUN7PARSE(.RESP,.M)
 D EQ("mllp a01 sent+ack AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 ; 2. A08 release address with "" over TCP MLLP
 K L
 S L(1)="MSH|^~\&|MLLP|CLI|śūnyatā7|OPENNESS|20261216||ADT^A08|702|P|2.5.1"
 S L(2)="PID|1||701||||||||"""""
 S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 D EQ("mllp a08 released addr",$D(^SUN7("BEING","701","ADDR")),0,.PASS,.FAIL)
 ; 3. QRY^A19 deprecated query over TCP MLLP
 K L
 S L(1)="MSH|^~\&|MLLP|CLI|śūnyatā7|OPENNESS|20261216||QRY^A19|703|P|2.3"
 S L(2)="QRD|20261216|R|I|Q703|||1^RD|701|DEM"
 S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 D PARSE^SUN7PARSE(.RESP,.M)
 D EQ("mllp qrd deprecated+pid",($$FIELD^SUN7PARSE(.M,"MSA",3)["QRD deprecated since 2000")&($$FIELD^SUN7PARSE(.M,"PID",5)="BELL^STRIKE"),1,.PASS,.FAIL)
 H 0.1
 D EQ("mllp server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T18(PASS,FAIL) ; two monks JOB dialogue over live loopback MLLP
 N TURNS,NOTES
 S TURNS=$$DIALOGUE^SUN7MONK(6,12576,1)
 S NOTES=+$O(^SUN7("BEING","108","NOTE",""),-1)
 D EQ("monks completed 6 turns",TURNS,6,.PASS,.FAIL)
 D EQ("monks merged 216 into 108",$G(^SUN7("BEING","108","ALIAS","216")),1,.PASS,.FAIL)
 D EQ("monks 108 in bardo",$G(^SUN7("BEING","108","STATUS")),"BARDO",.PASS,.FAIL)
 D EQ("monks exact 5 unique notes (no double-handle)",NOTES,5,.PASS,.FAIL)
 D EQ("monks last reply had ZKO",$G(^SUN7("MONK","LASTZKO"))["open sky",1,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T19(PASS,FAIL) ; ZSHOW soul snapshot, UTF-8 triad ($L/$ZL/$ZWIDTH), and $ZBITSTR
 N OUT,M,SI,SEENREL,SEENUT,SEENST
 D SNAP^SUN7META(.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("meta snap ORU",$$FIELD^SUN7PARSE(.M,"MSH",9,1),"ORU",.PASS,.FAIL)
 D EQ("meta snap UTF-8",$$FIELD^SUN7PARSE(.M,"MSH",18),"UNICODE UTF-8",.PASS,.FAIL)
 D EQ("meta snap ZBT eightfold",$$FIELD^SUN7PARSE(.M,"ZBT",3),"8",.PASS,.FAIL)
 S (SEENREL,SEENUT,SEENST)=0,SI=0
 F  S SI=$O(M("SEG",SI)) Q:'SI  D
 . Q:$G(M("SEG",SI))'="OBX"
 . I $G(M("SEG",SI,3,"R",1,1))="ZYRELEASE",$G(M("SEG",SI,5))["YottaDB" S SEENREL=1
 . I $G(M("SEG",SI,3,"R",1,1))="ZUT",+$G(M("SEG",SI,5))>0 S SEENUT=1
 . I $E($G(M("SEG",SI,3,"R",1,1)),1,6)="STACK_" S SEENST=1
 D EQ("meta snap has $ZYRELEASE",SEENREL,1,.PASS,.FAIL)
 D EQ("meta snap has $ZUT",SEENUT,1,.PASS,.FAIL)
 D EQ("meta snap has $STACK",SEENST,1,.PASS,.FAIL)
 ; UTF-8 triad: 無我 -> 2 chars, 6 bytes, 4 cols; śūnyatā7 -> 8 chars, 11 bytes, 8 cols
 D MEASURE^SUN7META("無我",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("meta triad 無我 $L=2",$G(M("SEG",5,5)),"2",.PASS,.FAIL)
 D EQ("meta triad 無我 $ZL=6",$G(M("SEG",6,5)),"6",.PASS,.FAIL)
 D EQ("meta triad 無我 $ZWIDTH=4",$G(M("SEG",7,5)),"4",.PASS,.FAIL)
 D MEASURE^SUN7META("śūnyatā7",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("meta triad śūnyatā7 $L=8",$G(M("SEG",5,5)),"8",.PASS,.FAIL)
 D EQ("meta triad śūnyatā7 $ZL=11",$G(M("SEG",6,5)),"11",.PASS,.FAIL)
 D EQ("meta triad śūnyatā7 $ZWIDTH=8",$G(M("SEG",7,5)),"8",.PASS,.FAIL)
 Q
 ;
T20(PASS,FAIL) ; $ZTRIGGER automatic karma (SET, KILL -> |""|, TROLLBACK atomicity, REMOVE)
 N OK,L,M,CNT,BEFORE
 D RESET^SUN7ADT
 S OK=$$REMOVE^SUN7TRIG(1)
 S OK=$$INSTALL^SUN7TRIG(1)
 D EQ("trig install ok",OK,1,.PASS,.FAIL)
 ; raw SET fires ADT^A08 + ZMT into ^SUN7("OUTBOX")
 S ^SUN7("BEING","108","LOC")="GARDEN^MAT-1"
 K L M L=^SUN7("OUTBOX",1)
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("trig SET emitted ADT^A08",$$FIELD^SUN7PARSE(.M,"MSH",9,2),"A08",.PASS,.FAIL)
 D EQ("trig SET PV1-3 loc",$$FIELD^SUN7PARSE(.M,"PV1",3),"GARDEN^MAT-1",.PASS,.FAIL)
 D EQ("trig SET ZMT metta",$$FIELD^SUN7PARSE(.M,"ZMT",3)["be at ease",1,.PASS,.FAIL)
 ; raw SET + KILL on ADDR emits |""| release state
 S ^SUN7("BEING","108","ADDR")="12 CEDAR PATH"
 K ^SUN7("BEING","108","ADDR")
 K L M L=^SUN7("OUTBOX",3)
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("trig KILL emitted released PID-11",$$FSTATE^SUN7PARSE(.M,"PID",11),"R",.PASS,.FAIL)
 ; sand mandala transaction rollback: TSTART + SET + TROLLBACK leaves zero new outbox
 S BEFORE=+$G(^SUN7("OUTBOX","SEQ"))
 TSTART ()
 S ^SUN7("BEING","108","LOC")="ILLUSION^MAT-99"
 TROLLBACK
 D EQ("trig TROLLBACK rolled back loc",$G(^SUN7("BEING","108","LOC")),"GARDEN^MAT-1",.PASS,.FAIL)
 D EQ("trig TROLLBACK rolled back outbox",+$G(^SUN7("OUTBOX","SEQ")),BEFORE,.PASS,.FAIL)
 ; remove triggers cleanly and verify no further emissions
 S OK=$$REMOVE^SUN7TRIG(1)
 D EQ("trig remove ok",OK,1,.PASS,.FAIL)
 S ^SUN7("BEING","108","LOC")="STILLNESS^MAT-0"
 D EQ("trig removed -> no new outbox",+$G(^SUN7("OUTBOX","SEQ")),BEFORE,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
