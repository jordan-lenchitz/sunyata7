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
 D T23(.PASS,.FAIL)
 D T24(.PASS,.FAIL)
 D T25(.PASS,.FAIL)
 D T26(.PASS,.FAIL)
 Q
 ;
RUNNET(PASS,FAIL) ; run live tcp socket + concurrency tests T17..T18, T21..T22, T27
 D T17(.PASS,.FAIL)
 D T18(.PASS,.FAIL)
 D T21(.PASS,.FAIL)
 D T22(.PASS,.FAIL)
 D T27(.PASS,.FAIL)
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
 ;
T21(PASS,FAIL) ; MLLP race condition tests: concurrent clients, rapid burst, persistent conn, zero-byte EOF
 N PORT,OK,I,L,RESP,M,DEV,RAW,RWIRE,PASSCNT,TICKS,ALLDONE,NOTE
 ; A. 4 concurrent JOB clients hitting one MLLP server simultaneously (forces W /WAIT READ vs CONNECT race)
 S PORT=12579
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT),^SUN7("RACE")
 J SERVEBG^SUN7MLLP(PORT,4,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 D EQ("race concurrent server bound",OK,1,.PASS,.FAIL)
 I OK D
 . F I=1:1:4 J RACECLI^SUN7TEST(PORT,I):(OUTPUT="/dev/null":ERROR="/dev/null")
 . S ALLDONE=0
 . F TICKS=1:1:160 D  Q:ALLDONE
 . . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . . H 0.05
 . S PASSCNT=0
 . F I=1:1:4 I $G(^SUN7("RACE",I,"OK"))=1 S PASSCNT=PASSCNT+1
 . D EQ("race 4 concurrent clients all AA",PASSCNT,4,.PASS,.FAIL)
 . H 0.1
 . D EQ("race concurrent server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; B. rapid 8-message sequential burst on fresh connections
 S PORT=12580
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,8,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S PASSCNT=0
 . F I=1:1:8 D
 . . K L,RESP,M
 . . S L(1)="MSH|^~\&|RACE|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|80"_I_"|P|2.5.1||||||UNICODE UTF-8"
 . . S L(2)="PID|1||800^^^RACE^MR||BURST^BELL"
 . . S L(3)="NTE|1|L|burst note "_I
 . . I $$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP) D
 . . . D PARSE^SUN7PARSE(.RESP,.M)
 . . . I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S PASSCNT=PASSCNT+1
 . D EQ("race 8-msg rapid burst all AA",PASSCNT,8,.PASS,.FAIL)
 . S NOTE=+$O(^SUN7("BEING","800","NOTE",""),-1)
 . D EQ("race 8-msg burst recorded 8 notes",NOTE,8,.PASS,.FAIL)
 . H 0.1
 . D EQ("race burst server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; C. multi-frame persistent single TCP connection (3 frames on 1 socket)
 S PORT=12581
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,3,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S DEV="MLLPPERSIST"_$J,PASSCNT=0
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T D
 . . F I=1:1:3 D
 . . . K L,RESP,M
 . . . S L(1)="MSH|^~\&|PERSIST|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|90"_I_"|P|2.5.1"
 . . . S L(2)="PID|1||900^^^PERSIST^MR||STILL^WATER"
 . . . S L(3)="NTE|1|L|persistent frame "_I
 . . . U DEV
 . . . W $C(11)_$$LINES2WIRE^SUN7MLLP(.L),!
 . . . S RAW="" R RAW:5
 . . . S RWIRE=$$UNWRAP^SUN7MLLP(RAW)
 . . . I RWIRE'="" D
 . . . . D WIRE2LINES^SUN7MLLP(RWIRE,.RESP)
 . . . . D PARSE^SUN7PARSE(.RESP,.M)
 . . . . I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S PASSCNT=PASSCNT+1
 . . C DEV
 . U $P
 . D EQ("race persistent 3-frame socket all AA",PASSCNT,3,.PASS,.FAIL)
 . H 0.1
 . D EQ("race persistent server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; D. zero-byte connect-and-close followed by real frame (must not hang or consume quota)
 S PORT=12582
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S DEV="MLLPEOF"_$J
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T C DEV
 . U $P
 . K L,RESP,M
 . S L(1)="MSH|^~\&|EOF|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|951|P|2.5.1"
 . S L(2)="PID|1||951^^^EOF^MR||AFTER^SILENCE"
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("race post-eof real frame AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . H 0.1
 . D EQ("race post-eof server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; E. rapid server restart / same-port reuse (5 consecutive bind-serve-exit cycles)
 S PORT=12583,PASSCNT=0
 F I=1:1:5 D
 . K ^SUN7("MLLP",PORT)
 . J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 . Q:'$$WAITREADY^SUN7MLLP(PORT,100)
 . K L,RESP,M
 . S L(1)="MSH|^~\&|REUSE|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|96"_I_"|P|2.5.1"
 . S L(2)="PID|1||960^^^REUSE^MR||CYCLE^"_I
 . I $$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP) D
 . . D PARSE^SUN7PARSE(.RESP,.M)
 . . I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S PASSCNT=PASSCNT+1
 . F TICKS=1:1:40 Q:'$D(^SUN7("MLLP",PORT,"READY"))  H 0.05
 D EQ("race 5x rapid same-port restart all AA",PASSCNT,5,.PASS,.FAIL)
 ; F. two MLLP servers running simultaneously on two ports with concurrent clients
 D RESET^SUN7ADT
 K ^SUN7("MLLP",12584),^SUN7("MLLP",12585),^SUN7("RACE")
 J SERVEBG^SUN7MLLP(12584,2,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 J SERVEBG^SUN7MLLP(12585,2,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(12584,100)&$$WAITREADY^SUN7MLLP(12585,100)
 D EQ("race dual servers both bound",OK,1,.PASS,.FAIL)
 I OK D
 . J RACECLI^SUN7TEST(12584,1):(OUTPUT="/dev/null":ERROR="/dev/null")
 . J RACECLI^SUN7TEST(12585,2):(OUTPUT="/dev/null":ERROR="/dev/null")
 . J RACECLI^SUN7TEST(12584,3):(OUTPUT="/dev/null":ERROR="/dev/null")
 . J RACECLI^SUN7TEST(12585,4):(OUTPUT="/dev/null":ERROR="/dev/null")
 . S ALLDONE=0
 . F TICKS=1:1:160 D  Q:ALLDONE
 . . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . . H 0.05
 . S PASSCNT=0
 . F I=1:1:4 I $G(^SUN7("RACE",I,"OK"))=1 S PASSCNT=PASSCNT+1
 . D EQ("race dual servers 4 clients all AA",PASSCNT,4,.PASS,.FAIL)
 . H 0.1
 . D EQ("race dual servers both exited cleanly",('$D(^SUN7("MLLP",12584,"READY")))&('$D(^SUN7("MLLP",12585,"READY"))),1,.PASS,.FAIL)
 ; G. large 16KB UTF-8 frame over live loopback MLLP
 S PORT=12586
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . N BIG,K
 . S BIG="" F K=1:1:512 S BIG=BIG_"śūnyatā7_無我_108_"
 . K L,RESP,M
 . S L(1)="MSH|^~\&|BIG|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|971|P|2.5.1||||||UNICODE UTF-8"
 . S L(2)="PID|1||971^^^BIG^MR||LOTUS^WIDE"
 . S L(3)="NTE|1|L|"_BIG
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("race 16kb utf8 mllp AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . D EQ("race 16kb utf8 mllp note intact",$G(^SUN7("BEING","971","NOTE",1)),BIG,.PASS,.FAIL)
 . H 0.1
 . D EQ("race 16kb mllp server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; H. unreachable port returns 0 cleanly
 K L,RESP
 S L(1)="MSH|^~\&|DEAD|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|972|P|2.5.1"
 S L(2)="PID|1||972||UNREACHABLE^PORT"
 D EQ("race unreachable port returns 0",$$SEND^SUN7MLLP("127.0.0.1",19997,.L,.RESP),0,.PASS,.FAIL)
 ; I. port conflict: second SERVE on bound port must fail cleanly without clobbering first server
 S PORT=12587
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . N FIRSTPID S FIRSTPID=$G(^SUN7("MLLP",PORT,"READY"))
 . J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 . H 0.2
 . D EQ("race port conflict keeps first server READY",$G(^SUN7("MLLP",PORT,"READY")),FIRSTPID,.PASS,.FAIL)
 . K L,RESP,M
 . S L(1)="MSH|^~\&|CONF|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|973|P|2.5.1"
 . S L(2)="PID|1||973||FIRST^SURVIVES"
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("race first server still serves AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . H 0.1
 . D EQ("race first server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; J. adversarial wire frames: partial/truncated EOF, blank MLLP, missing VT, non-MSH payload
 S PORT=12588
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,2,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . ; J1: partial frame without closing $C(28,13), then disconnect
 . S DEV="MLLPADV1"_$J
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T U DEV W $C(11)_"MSH|^~\&|PARTIAL|CUT" C DEV
 . ; J2: blank MLLP frame ($C(11,28,13))
 . S DEV="MLLPADV2"_$J
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T U DEV W $C(11,28,13) C DEV
 . U $P
 . ; J3: valid HL7 frame missing leading $C(11) -> still handled and returns AA (quota 1/2)
 . S DEV="MLLPADV3"_$J,RAW=""
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T D
 . . U DEV
 . . W "MSH|^~\&|NOVT|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|974|P|2.5.1"_$C(13)_"PID|1||974||NO^VT"_$C(13),!
 . . R RAW:5
 . . C DEV
 . U $P
 . S RWIRE=$$UNWRAP^SUN7MLLP(RAW)
 . K RESP,M I RWIRE'="" D WIRE2LINES^SUN7MLLP(RWIRE,.RESP),PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("race missing-VT frame returns AA",$$FIELD^SUN7PARSE(.M,"MSA",1),"AA",.PASS,.FAIL)
 . ; J4: non-MSH payload over live MLLP -> returns AE cleanly (quota 2/2)
 . K L,RESP,M
 . S L(1)="PID|1||975||NO^MSH"
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("race non-MSH over MLLP returns AE",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AE"),1,.PASS,.FAIL)
 . H 0.1
 . D EQ("race adversarial server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 K ^SUN7("RACE")
 D RESET^SUN7ADT
 Q
 ;
T22(PASS,FAIL) ; multi-process global & $ZTRIGGER concurrency race tests
 N I,TICKS,ALLDONE,NCNT,HCNT,OCNT,SEQ,BAD,M,L,OK
 ; A. 4 concurrent JOB workers appending notes + hist to the SAME MRN via HANDLE^SUN7ADT
 D RESET^SUN7ADT
 K ^SUN7("RACE")
 S L(1)="MSH|^~\&|RACE|INIT|śūnyatā7|OPENNESS|20261216||ADT^A01|1000|P|2.5.1"
 S L(2)="PID|1||500^^^RACE^MR||SHARED^BEING"
 D HANDLE^SUN7ADT(.L,.M)
 F I=1:1:4 J ADTRACEW^SUN7TEST(I,10):(OUTPUT="/dev/null":ERROR="/dev/null")
 S ALLDONE=0
 F TICKS=1:1:160 D  Q:ALLDONE
 . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . H 0.05
 S (NCNT,I)=0 F  S I=$O(^SUN7("BEING","500","NOTE",I)) Q:'I  S NCNT=NCNT+1
 S (HCNT,I)=0 F  S I=$O(^SUN7("BEING","500","HIST",I)) Q:'I  S HCNT=HCNT+1
 D EQ("race 4x10 concurrent ADT notes no lost updates",NCNT,40,.PASS,.FAIL)
 D EQ("race 4x10 concurrent ADT hist no lost updates",HCNT,41,.PASS,.FAIL)
 ; B. 4 concurrent JOB workers mutating ^SUN7 with $ZTRIGGER + TROLLBACK contention
 D RESET^SUN7ADT
 K ^SUN7("RACE")
 S OK=$$REMOVE^SUN7TRIG(1)
 S OK=$$INSTALL^SUN7TRIG(1)
 D EQ("race trig install ok",OK,1,.PASS,.FAIL)
 F I=1:1:4 J TRIGRACEW^SUN7TEST(I,10):(OUTPUT="/dev/null":ERROR="/dev/null")
 S ALLDONE=0
 F TICKS=1:1:160 D  Q:ALLDONE
 . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . H 0.05
 S (OCNT,BAD,SEQ)=0
 F  S SEQ=$O(^SUN7("OUTBOX",SEQ)) Q:'SEQ  D
 . S OCNT=OCNT+1
 . K L,M M L=^SUN7("OUTBOX",SEQ)
 . D PARSE^SUN7PARSE(.L,.M)
 . I $$FIELD^SUN7PARSE(.M,"MSH",9,2)'="A08" S BAD=BAD+1
 . I $$FIELD^SUN7PARSE(.M,"ZMT",3)'["be at ease" S BAD=BAD+1
 D EQ("race 4x10 concurrent trigger outbox exact count",OCNT,40,.PASS,.FAIL)
 D EQ("race concurrent trigger outbox all valid HL7+ZMT",BAD,0,.PASS,.FAIL)
 S OK=$$REMOVE^SUN7TRIG(1)
 ; C. 4 concurrent JOB workers performing 40 atomic A17 bed swaps (beds must remain distinct)
 D RESET^SUN7ADT
 K ^SUN7("RACE")
 K L S L(1)="MSH|^~\&|SWAP|INIT|śūnyatā7|OPENNESS|20261216||ADT^A01|1101|P|2.5.1",L(2)="PID|1||601||WEST^MONK",L(3)="PV1|1|I|BED-A"
 D HANDLE^SUN7ADT(.L,.M)
 K L S L(1)="MSH|^~\&|SWAP|INIT|śūnyatā7|OPENNESS|20261216||ADT^A01|1102|P|2.5.1",L(2)="PID|1||602||EAST^MONK",L(3)="PV1|1|I|BED-B"
 D HANDLE^SUN7ADT(.L,.M)
 F I=1:1:4 J SWAPRACEW^SUN7TEST(I,10):(OUTPUT="/dev/null":ERROR="/dev/null")
 S ALLDONE=0
 F TICKS=1:1:160 D  Q:ALLDONE
 . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . H 0.05
 N L1,L2
 S L1=$G(^SUN7("BEING","601","LOC")),L2=$G(^SUN7("BEING","602","LOC"))
 D EQ("race 4x10 concurrent A17 swaps keep distinct beds",(L1'=L2)&((L1="BED-A")!(L1="BED-B"))&((L2="BED-A")!(L2="BED-B")),1,.PASS,.FAIL)
 ; D. concurrent A40 merges interleaved with A08 updates and QRY^A19 queries
 D RESET^SUN7ADT
 K ^SUN7("RACE")
 F I=701:1:704 D
 . K L S L(1)="MSH|^~\&|MRG|INIT|śūnyatā7|OPENNESS|20261216||ADT^A01|130"_I_"|P|2.5.1"
 . S L(2)="PID|1||"_I_"||BEING^"_I,L(3)="NTE|1|L|origin "_I
 . D HANDLE^SUN7ADT(.L,.M)
 J MRGRACEW^SUN7TEST(1,701,702):(OUTPUT="/dev/null":ERROR="/dev/null")
 J MRGRACEW^SUN7TEST(2,701,703):(OUTPUT="/dev/null":ERROR="/dev/null")
 J MRGRACEW^SUN7TEST(3,701,704):(OUTPUT="/dev/null":ERROR="/dev/null")
 J QRYRACEW^SUN7TEST(4):(OUTPUT="/dev/null":ERROR="/dev/null")
 S ALLDONE=0
 F TICKS=1:1:160 D  Q:ALLDONE
 . I $D(^SUN7("RACE",1,"DONE")),$D(^SUN7("RACE",2,"DONE")),$D(^SUN7("RACE",3,"DONE")),$D(^SUN7("RACE",4,"DONE")) S ALLDONE=1 Q
 . H 0.05
 D EQ("race concurrent merge all resolve to 701",($$RESOLVE^SUN7ADT("702")="701")&($$RESOLVE^SUN7ADT("703")="701")&($$RESOLVE^SUN7ADT("704")="701"),1,.PASS,.FAIL)
 D EQ("race concurrent merge all aliases kept",$G(^SUN7("BEING","701","ALIAS","702"))&$G(^SUN7("BEING","701","ALIAS","703"))&$G(^SUN7("BEING","701","ALIAS","704")),1,.PASS,.FAIL)
 D EQ("race concurrent qry+a08 worker clean",$G(^SUN7("RACE",4,"OK")),1,.PASS,.FAIL)
 K ^SUN7("RACE")
 D RESET^SUN7ADT
 Q
 ;
MRGRACEW(ID,SURV,PRIOR) ; background worker merging PRIOR into SURV
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N L,ACK
 S L(1)="MSH|^~\&|MRG|W"_ID_"|śūnyatā7|OPENNESS|20261216||ADT^A40|M"_ID_"|P|2.5.1"
 S L(2)="PID|1||"_SURV
 S L(3)="MRG|"_PRIOR
 D HANDLE^SUN7ADT(.L,.ACK)
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
 ;
QRYRACEW(ID) ; background worker issuing interleaved A08 and QRY^A19 during merges
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N K,MRN,L,ACK,AM,OK
 S OK=1
 F K=1:1:8 D
 . S MRN=701+(K#4)
 . K L,ACK,AM
 . S L(1)="MSH|^~\&|QRY|W"_ID_"|śūnyatā7|OPENNESS|20261216||QRY^A19|Q"_K_"|P|2.3"
 . S L(2)="QRD|20261216|R|I|Q"_K_"|||1^RD|"_MRN_"|DEM"
 . D HANDLE^SUN7ADT(.L,.ACK)
 . D PARSE^SUN7PARSE(.ACK,.AM)
 . I $$FIELD^SUN7PARSE(.AM,"MSH",9,1)'="ADR" S OK=0
 . K L,ACK
 . S L(1)="MSH|^~\&|UPD|W"_ID_"|śūnyatā7|OPENNESS|20261216||ADT^A08|U"_K_"|P|2.5.1"
 . S L(2)="PID|1||701",L(3)="NTE|1|L|during merge "_K
 . D HANDLE^SUN7ADT(.L,.ACK)
 S ^SUN7("RACE",ID,"OK")=OK
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
 ;
SWAPRACEW(ID,COUNT) ; background worker firing COUNT A17 swaps between 601 and 602
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N K,L,ACK
 F K=1:1:COUNT D
 . K L,ACK
 . S L(1)="MSH|^~\&|SWAP|W"_ID_"|śūnyatā7|OPENNESS|20261216||ADT^A17|S"_ID_"_"_K_"|P|2.5.1"
 . S L(2)="PID|1||601"
 . S L(3)="PID|2||602"
 . D HANDLE^SUN7ADT(.L,.ACK)
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
 ;
T23(PASS,FAIL) ; audit edge cases: blank inputs, bad hex escapes, bad tetra ref, direct self-merge, math edges
 N L,M,OUT
 ; blank input array -> PARSE initializes default delims safely
 K L
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("audit blank parse count 0",M("COUNT"),0,.PASS,.FAIL)
 D EQ("audit blank parse default delim",$G(M("DELIM","F")),"|",.PASS,.FAIL)
 ; blank input to koan filters must not crash
 D DROPPIPE^SUN7KOAN(.L,.OUT,"PID")
 D EQ("audit blank droppipe count 0",OUT,0,.PASS,.FAIL)
 D ZKO^SUN7KOAN(.L,.OUT,"silence")
 D EQ("audit blank zko appends 1",OUT,1,.PASS,.FAIL)
 D DISSOLVE^SUN7KOAN(.L,.OUT)
 D EQ("audit blank dissolve count 0",OUT,0,.PASS,.FAIL)
 D ZCORPSE^SUN7KOAN(.L,.OUT)
 D EQ("audit blank zcorpse count 5",OUT,5,.PASS,.FAIL)
 ; malformed hex escapes must NOT inject NUL ($C(0)), valid hex still decodes
 K L
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ORU^R01|1201|P|2.5.1"
 S L(2)="NTE|1|L|\XZZ\|\X4\|\X\|\X4142\"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("audit bad hex XZZ literal",$$FIELD^SUN7PARSE(.M,"NTE",3),"\XZZ\",.PASS,.FAIL)
 D EQ("audit odd hex X4 literal",$$FIELD^SUN7PARSE(.M,"NTE",4),"\X4\",.PASS,.FAIL)
 D EQ("audit bare X literal",$$FIELD^SUN7PARSE(.M,"NTE",5),"\X\",.PASS,.FAIL)
 D EQ("audit valid hex X4142 -> AB",$$FIELD^SUN7PARSE(.M,"NTE",6),"AB",.PASS,.FAIL)
 ; invalid reference to SUN7CAT TREE must not crash
 D TREE^SUN7CAT("^SUN7(broken",.OUT)
 D EQ("audit bad tetra ref safe",$G(OUT(1))["invalid reference",1,.PASS,.FAIL)
 ; direct MERGEONE self-merge guard
 D RESET^SUN7ADT
 S ^SUN7("BEING","108","NAME")="CLOUD^STILL"
 D MERGEONE^SUN7ADT("108","108")
 D EQ("audit direct self-merge preserves being",$G(^SUN7("BEING","108","NAME")),"CLOUD^STILL",.PASS,.FAIL)
 ; math koan additional error guards
 D EQ("audit zma mod zero -> MU",$$EVALM^SUN7KOAN("1#0"),"MU",.PASS,.FAIL)
 D EQ("audit zma intdiv zero -> MU",$$EVALM^SUN7KOAN("1\0"),"MU",.PASS,.FAIL)
 D EQ("audit zma overflow -> MU",$$EVALM^SUN7KOAN("10**9999"),"MU",.PASS,.FAIL)
 D EQ("audit zma unclosed paren -> MU",$$EVALM^SUN7KOAN("(((1+2"),"MU",.PASS,.FAIL)
 D EQ("audit zma spaces -> MU",$$EVALM^SUN7KOAN("   "),"MU",.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T24(PASS,FAIL) ; parser/emitter/ADT coverage gaps: \.br\, subcomponents, v2.7 trunc, cycle guard, links on A40, QRF, error ACKs
 N L,M,OUT,M2,ACK,AM
 ; 1. \.br\ line-break escape roundtrip
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ORU^R01|1401|P|2.5.1"
 S L(2)="NTE|1|L|line1\.br\line2"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("gap .br unescapes to LF",$$FIELD^SUN7PARSE(.M,"NTE",3),"line1"_$C(10)_"line2",.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("gap .br roundtrip",OUT(2),L(2),.PASS,.FAIL)
 ; 2. subcomponents (&), released subcomponent (""), escaped subcomponent (\T\)
 K L
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1402|P|2.5.1"
 S L(2)="PID|1||108^sub1&""""&a\T\b"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("gap subcomp 1",$G(M("SEG",2,3,"R",1,2,1)),"sub1",.PASS,.FAIL)
 D EQ("gap subcomp 2 released",$G(M("SEG",2,3,"R",1,2,2,"STATE")),"R",.PASS,.FAIL)
 D EQ("gap subcomp 3 unescaped &",$G(M("SEG",2,3,"R",1,2,3)),"a&b",.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("gap subcomp roundtrip",OUT(2),L(2),.PASS,.FAIL)
 ; 3. HL7 v2.7 5th encoding char (truncation #)
 K L
 S L(1)="MSH|^~\&#|A|B|C|D|20261216||ADT^A01|1403|P|2.7"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("gap v2.7 trunc char D(T)",M("DELIM","T"),"#",.PASS,.FAIL)
 D EMIT^SUN7EMIT(.M,.OUT)
 D EQ("gap v2.7 trunc roundtrip",OUT(1),L(1),.PASS,.FAIL)
 ; 4. RESOLVE cycle guard (must terminate on circular MERGED pointers)
 D RESET^SUN7ADT
 S ^SUN7("MERGED","CYC1")="CYC2",^SUN7("MERGED","CYC2")="CYC1"
 D EQ("gap resolve cycle terminates",$$RESOLVE^SUN7ADT("CYC1")'="",1,.PASS,.FAIL)
 ; 5. A40 merge re-wires bidirectional LINK entries
 D RESET^SUN7ADT
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1404|P|2.5.1",L(2)="PID|1||1||ONE" D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||2||TWO" D HANDLE^SUN7ADT(.L,.ACK)
 S L(2)="PID|1||3||THREE" D HANDLE^SUN7ADT(.L,.ACK)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A24|1405|P|2.5.1",L(2)="PID|1||2",L(3)="PID|2||3" D HANDLE^SUN7ADT(.L,.ACK)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A40|1406|P|2.5.1",L(2)="PID|1||1",L(3)="MRG|2" D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("gap a40 rewires link 1->3",$G(^SUN7("BEING","1","LINK","3")),1,.PASS,.FAIL)
 D EQ("gap a40 rewires link 3->1",$G(^SUN7("BEING","3","LINK","1")),1,.PASS,.FAIL)
 D EQ("gap a40 drops stale link 3->2",$D(^SUN7("BEING","3","LINK","2")),0,.PASS,.FAIL)
 ; 6. QRF-1 fallback in DOQRY when QRD-8 is absent
 K L
 S L(1)="MSH|^~\&|LEGACY|SHIP|śūnyatā7|OPENNESS|20261216||QRY^A19|1407|P|2.3"
 S L(2)="QRD|20261216|R|I|Q1407|||1^RD||DEM"
 S L(3)="QRF|1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("gap qrf-1 fallback returns PID",$$FIELD^SUN7PARSE(.AM,"PID",3,1),"1",.PASS,.FAIL)
 ; 7. error ACK (AE) paths across A03, A08, A17, A21, A22, A24, A37, A40
 N EV,ERRS
 S ERRS=0
 F EV="A03","A08","A21","A22" D
 . K L,ACK,AM
 . S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^"_EV_"|1410|P|2.5.1",L(2)="PID|1||99999"
 . D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 . I $$FIELD^SUN7PARSE(.AM,"MSA",1)'="AE" S ERRS=ERRS+1
 F EV="A17","A24","A37" D
 . K L,ACK,AM
 . S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^"_EV_"|1411|P|2.5.1",L(2)="PID|1||1"
 . D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 . I $$FIELD^SUN7PARSE(.AM,"MSA",1)'="AE" S ERRS=ERRS+1
 K L,ACK,AM
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A40|1412|P|2.5.1",L(2)="PID|1||1"
 D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 I $$FIELD^SUN7PARSE(.AM,"MSA",1)'="AE" S ERRS=ERRS+1
 D EQ("gap error AE paths across all ADT events",ERRS,0,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T25(PASS,FAIL) ; $ZTRIGGER branches (NAME/DOB/SEX/CLASS, ZKILL, idempotent install/remove, live ADT+trigger)
 N OK,L,M,ACK,SEQ,BAD,SEENNAME,SEENDOB,SEENSEX,SEENCLS,SEENZK
 D RESET^SUN7ADT
 ; 1. idempotent double install / double remove
 S OK=$$REMOVE^SUN7TRIG(1)
 S OK=$$REMOVE^SUN7TRIG(1)
 D EQ("gap trig double remove ok",OK,1,.PASS,.FAIL)
 S OK=$$INSTALL^SUN7TRIG(1)
 S OK=$$INSTALL^SUN7TRIG(1)
 D EQ("gap trig double install ok",OK,1,.PASS,.FAIL)
 ; 2. NAME, DOB, SEX, CLASS branches
 S ^SUN7("BEING","108","NAME")="CLOUD^MORNING"
 S ^SUN7("BEING","108","DOB")="19700101"
 S ^SUN7("BEING","108","SEX")="U"
 S ^SUN7("BEING","108","CLASS")="I"
 ; 3. ZKILL on ADDR with a child subscript: fires ONKILL while keeping child
 S ^SUN7("BEING","108","ADDR")="7 LOTUS LN"
 S ^SUN7("BEING","108","ADDR","META")="kept"
 ZK ^SUN7("BEING","108","ADDR")
 D EQ("gap trig ZKILL kept child",$G(^SUN7("BEING","108","ADDR","META")),"kept",.PASS,.FAIL)
 S (SEENNAME,SEENDOB,SEENSEX,SEENCLS,SEENZK,SEQ)=0
 F  S SEQ=$O(^SUN7("OUTBOX",SEQ)) Q:'SEQ  D
 . K L,M M L=^SUN7("OUTBOX",SEQ) D PARSE^SUN7PARSE(.L,.M)
 . I $$FIELD^SUN7PARSE(.M,"PID",5)="CLOUD^MORNING" S SEENNAME=1
 . I $$FIELD^SUN7PARSE(.M,"PID",7)="19700101" S SEENDOB=1
 . I $$FIELD^SUN7PARSE(.M,"PID",8)="U" S SEENSEX=1
 . I $$FIELD^SUN7PARSE(.M,"PV1",2)="I" S SEENCLS=1
 . I $$FSTATE^SUN7PARSE(.M,"PID",11)="R" S SEENZK=1
 D EQ("gap trig NAME+DOB+SEX+CLASS+ZKILL all emitted",SEENNAME&SEENDOB&SEENSEX&SEENCLS&SEENZK,1,.PASS,.FAIL)
 ; 4. live HANDLE^SUN7ADT with active triggers: SKIPKEY suppresses NOTE/HIST/ALIAS/LINK
 D RESET^SUN7ADT
 K L
 S L(1)="MSH|^~\&|TRG|ADT|śūnyatā7|OPENNESS|20261216||ADT^A01|1501|P|2.5.1"
 S L(2)="PID|1||208||RIVER^CLEAR||19800202|U|||9 BAMBOO WAY"
 S L(3)="PV1|1|I|WEST^1"
 S L(4)="NTE|1|L|note must not fire trigger"
 D HANDLE^SUN7ADT(.L,.ACK)
 S (BAD,SEQ)=0
 F  S SEQ=$O(^SUN7("OUTBOX",SEQ)) Q:'SEQ  D
 . K L,M M L=^SUN7("OUTBOX",SEQ) D PARSE^SUN7PARSE(.L,.M)
 . N NTE3 S NTE3=$$FIELD^SUN7PARSE(.M,"NTE",3)
 . I (NTE3["key=NOTE")!(NTE3["key=HIST")!(NTE3["key=ALIAS")!(NTE3["key=LINK") S BAD=BAD+1
 . I $$FIELD^SUN7PARSE(.M,"MSH",9,2)'="A08" S BAD=BAD+1
 D EQ("gap live ADT+trigger outbox arose",+$G(^SUN7("OUTBOX","SEQ"))>0,1,.PASS,.FAIL)
 D EQ("gap live ADT+trigger SKIPKEY clean",BAD,0,.PASS,.FAIL)
 S OK=$$REMOVE^SUN7TRIG(1)
 D RESET^SUN7ADT
 Q
 ;
T26(PASS,FAIL) ; unhappy-path suite: malformed MSH, out-of-bounds, ADT error/edge matrix, koan/cat/math adversarial
 N L,M,OUT,ACK,AM,EV,ERRS,EX,BAD
 ; 1. malformed/short MSH & CR/LF-only wire
 D PARSEWIRE^SUN7PARSE($C(13,10,13,10),.M)
 D EQ("unhappy crlf-only wire count 0",M("COUNT"),0,.PASS,.FAIL)
 K L S L(1)="MSH|" D PARSE^SUN7PARSE(.L,.M)
 D EQ("unhappy 4-char MSH fallback delim",M("DELIM","F"),"|",.PASS,.FAIL)
 K L S L(1)="MSH||A|B|C|D" D PARSE^SUN7PARSE(.L,.M)
 D EQ("unhappy blank MSH-2 fallback comp",M("DELIM","C"),"^",.PASS,.FAIL)
 K L S L(1)="MSH|^~|A|B|C|D" D PARSE^SUN7PARSE(.L,.M)
 D EQ("unhappy partial MSH-2 keeps ^ and defaults \",M("DELIM","C")_M("DELIM","E"),"^\",.PASS,.FAIL)
 ; 2. out-of-bounds field/comp/rep/segment lookups & unknown escape preserved
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ORU^R01|1601|P|2.5.1"
 S L(2)="NTE|1|L|\H\bold\N\"
 D PARSE^SUN7PARSE(.L,.M)
 D EQ("unhappy oob field is blank",$$FIELD^SUN7PARSE(.M,"NTE",999,9,9),"",.PASS,.FAIL)
 D EQ("unhappy missing seg field is blank",$$FIELD^SUN7PARSE(.M,"NOSEG",1),"",.PASS,.FAIL)
 D EQ("unhappy missing seg fstate is O",$$FSTATE^SUN7PARSE(.M,"NOSEG",1),"O",.PASS,.FAIL)
 D EQ("unhappy unknown escape preserved",$$FIELD^SUN7PARSE(.M,"NTE",3),"\H\bold\N\",.PASS,.FAIL)
 ; 3. ADT unsupported event code -> AR with ERR 201
 D RESET^SUN7ADT
 K L,ACK,AM
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A99|1602|P|2.5.1",L(2)="PID|1||108"
 D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unhappy ADT^A99 returns AR",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AR",.PASS,.FAIL)
 D EQ("unhappy ADT^A99 ERR 201",$$FIELD^SUN7PARSE(.AM,"ERR",3,1),"201",.PASS,.FAIL)
 ; 4. ADT missing MRN across every event returns AE
 S ERRS=0
 F EV="A01","A03","A08","A11","A17","A21","A22","A24","A37","A40" D
 . K L,ACK,AM
 . S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^"_EV_"|1603|P|2.5.1",L(2)="PID|1||"
 . D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 . I $$FIELD^SUN7PARSE(.AM,"MSA",1)'="AE" S ERRS=ERRS+1
 D EQ("unhappy missing MRN AE across all 10 events",ERRS,0,.PASS,.FAIL)
 ; 5. QRY^A19 with no QRD and no QRF -> AR unspecified, no PID
 K L,ACK,AM
 S L(1)="MSH|^~\&|A|B|C|D|20261216||QRY^A19|1604|P|2.3"
 D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unhappy QRY no QRD/QRF returns AR",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AR",.PASS,.FAIL)
 D EQ("unhappy QRY no QRD/QRF says unspecified",$$FIELD^SUN7PARSE(.AM,"MSA",3)["unspecified",1,.PASS,.FAIL)
 D EQ("unhappy QRY no QRD/QRF omits PID",$$FIELD^SUN7PARSE(.AM,"PID",3,1),"",.PASS,.FAIL)
 ; 6. A17 swap when one being has LOC and the other has no LOC (tests ELSE KILL branch)
 D RESET^SUN7ADT
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1605|P|2.5.1",L(2)="PID|1||10||HAS^BED",L(3)="PV1|1|I|WARD^1" D HANDLE^SUN7ADT(.L,.ACK)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1606|P|2.5.1",L(2)="PID|1||20||NO^BED" D HANDLE^SUN7ADT(.L,.ACK)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A17|1607|P|2.5.1",L(2)="PID|1||10",L(3)="PID|2||20" D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("unhappy A17 one-sided swap moves LOC to 20",$G(^SUN7("BEING","20","LOC")),"WARD^1",.PASS,.FAIL)
 D EQ("unhappy A17 one-sided swap kills LOC on 10",$D(^SUN7("BEING","10","LOC")),0,.PASS,.FAIL)
 ; 7. A11 cancel on unarisen MRN + double A03 discharge + A08 on merged prior
 K L,ACK,AM
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A11|1608|P|2.5.1",L(2)="PID|1||8888"
 D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unhappy A11 on unarisen returns AA",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AA",.PASS,.FAIL)
 K L,ACK,AM
 S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A03|1609|P|2.5.1",L(2)="PID|1||20"
 D HANDLE^SUN7ADT(.L,.ACK),HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unhappy double A03 stays LIBERATED",($$FIELD^SUN7PARSE(.AM,"MSA",1)="AA")&($G(^SUN7("BEING","20","STATUS"))="LIBERATED"),1,.PASS,.FAIL)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A40|1610|P|2.5.1",L(2)="PID|1||10",L(3)="MRG|20" D HANDLE^SUN7ADT(.L,.ACK)
 K L,ACK,AM S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A08|1611|P|2.5.1",L(2)="PID|1||20||GHOST^UPD" D HANDLE^SUN7ADT(.L,.ACK),PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("unhappy A08 on merged prior returns AE",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AE",.PASS,.FAIL)
 ; 8. koan unhappy paths: DROPPIPE missing target & bare seg, UNNEST no envelope & envelope-only, DRIFT negative steps
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1612|P|2.5.1",L(2)="PID"
 D DROPPIPE^SUN7KOAN(.L,.OUT,"ZZZ")
 D EQ("unhappy droppipe missing target unchanged",OUT,2,.PASS,.FAIL)
 D DROPPIPE^SUN7KOAN(.L,.OUT,"PID")
 D EQ("unhappy droppipe bare seg unchanged",OUT,2,.PASS,.FAIL)
 D UNNEST^SUN7KOAN(.L,.OUT)
 D EQ("unhappy unnest plain msg unchanged",OUT,2,.PASS,.FAIL)
 K L S L(1)="FHS|^~\&",L(2)="BHS|^~\&",L(3)="BTS|0",L(4)="FTS|0"
 D UNNEST^SUN7KOAN(.L,.OUT)
 D EQ("unhappy unnest envelopes-only gives 0",OUT,0,.PASS,.FAIL)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1613|P|2.5.1"
 D DRIFT^SUN7KOAN(.L,.OUT,-5)
 D EQ("unhappy drift negative steps defaults to world 3",$E(OUT(1),4),"!",.PASS,.FAIL)
 ; 9. EVALM injection & malformed arithmetic matrix
 S BAD=0
 F EX="1;H 5","1,$H","$ZC(""id"")","1+""a""","/","+","1++","()","1/0.0" D
 . I $$EVALM^SUN7KOAN(EX)'="MU" S BAD=BAD+1
 D EQ("unhappy EVALM rejects all 9 adversarial exprs",BAD,0,.PASS,.FAIL)
 ; 10. SUN7CAT embedded double quotes in subscripts
 D RESET^SUN7ADT
 S ^SUN7("Q""QUOTE""","LEAF")="ok"
 D TREE^SUN7CAT("^SUN7",.OUT)
 D EQ("unhappy cat handles embedded quote subscript",OUT'<3,1,.PASS,.FAIL)
 ; 11. REDELIM delimiter collision guard + embedded "" inside arisen value
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1614|P|2.5.1"
 S L(2)="PID|1||108||THE """"REAL"""" CLOUD^STILL"
 D REDELIM^SUN7EMIT(.L,"|",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("unhappy redelim ignores colliding |",M("DELIM","C"),"^",.PASS,.FAIL)
 D REDELIM^SUN7EMIT(.L,"^^",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("unhappy redelim ignores multi-char delim",M("DELIM","C"),"^",.PASS,.FAIL)
 D EQ("unhappy embedded quotes stay arisen A",$$FSTATE^SUN7PARSE(.M,"PID",5),"A",.PASS,.FAIL)
 D EQ("unhappy embedded quotes value preserved",$$FIELD^SUN7PARSE(.M,"PID",5,1),"THE """"REAL"""" CLOUD",.PASS,.FAIL)
 ; 12. blank-argument defaults: MEASURE(""), ZMATH(""), ZKO("")
 D MEASURE^SUN7META("",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("unhappy measure blank default 無我",$G(M("SEG",4,5)),"無我",.PASS,.FAIL)
 D ZMATH^SUN7KOAN("",.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("unhappy zmath blank default 9",$$FIELD^SUN7PARSE(.M,"ZMA",3),"9",.PASS,.FAIL)
 K L S L(1)="MSH|^~\&|A|B|C|D|20261216||ADT^A01|1615|P|2.5.1"
 D ZKO^SUN7KOAN(.L,.OUT,"")
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("unhappy zko blank default text",$$FIELD^SUN7PARSE(.M,"ZKO",2),"no delimiter stands alone",.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
T27(PASS,FAIL) ; MLLP+trigger cross-process, fragmented/pipelined TCP, idle timeout, and SUN7MONK edges
 N PORT,OK,L,RESP,M,DEV,RAW,RAW2,RWIRE,TICKS,SEENREL,SEQ,TURNS
 ; A. live MLLP server with active $ZTRIGGER across JOB process boundary
 S PORT=12590
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 S OK=$$REMOVE^SUN7TRIG(1)
 S OK=$$INSTALL^SUN7TRIG(1)
 J SERVEBG^SUN7MLLP(PORT,2,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . K L,RESP,M
 . S L(1)="MSH|^~\&|MTRG|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1701|P|2.5.1||||||UNICODE UTF-8"
 . S L(2)="PID|1||308^^^MTRG^MR||BELL^TRIGGER||19700101|U|||5 PINE RD"
 . S L(3)="PV1|1|I|BELL-HALL^1"
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("xproc mllp+trig A01 AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . K L,RESP,M
 . S L(1)="MSH|^~\&|MTRG|CLI|śūnyatā7|OPENNESS|20261216||ADT^A08|1702|P|2.5.1"
 . S L(2)="PID|1||308||||||||"""""
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("xproc mllp+trig A08 AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . S (SEENREL,SEQ)=0
 . F  S SEQ=$O(^SUN7("OUTBOX",SEQ)) Q:'SEQ  D
 . . K L,M M L=^SUN7("OUTBOX",SEQ) D PARSE^SUN7PARSE(.L,.M)
 . . I $$FSTATE^SUN7PARSE(.M,"PID",11)="R" S SEENREL=1
 . D EQ("xproc mllp+trig outbox saw released PID-11",SEENREL,1,.PASS,.FAIL)
 . H 0.1
 . D EQ("xproc mllp+trig server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 S OK=$$REMOVE^SUN7TRIG(1)
 ; B. fragmented TCP write (one MLLP frame split across 2 writes with 50ms pause)
 S PORT=12591
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S DEV="MLLPFRAG"_$J,RAW=""
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T D
 . . U DEV
 . . W $C(11)_"MSH|^~\&|FRAG|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1703|P|2.5.1"_$C(13)
 . . H 0.05
 . . W "PID|1||309||SPLIT^FRAME"_$C(13),!
 . . R RAW:5
 . . C DEV
 . U $P
 . S RWIRE=$$UNWRAP^SUN7MLLP(RAW)
 . K RESP,M I RWIRE'="" D WIRE2LINES^SUN7MLLP(RWIRE,.RESP),PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("tcp fragmented frame returns AA",$$FIELD^SUN7PARSE(.M,"MSA",1),"AA",.PASS,.FAIL)
 . H 0.1
 . D EQ("tcp fragmented server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; C. pipelined TCP write (two full MLLP frames sent in one W before reading ACKs)
 S PORT=12592
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,2,"ADT"):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S DEV="MLLPPIPE"_$J,(RAW,RAW2)=""
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":DELIMITER=$C(28,13):NOWRAP:CHSET="UTF-8"):5:"SOCKET"
 . I $T D
 . . U DEV
 . . N F1,F2
 . . S F1=$C(11)_"MSH|^~\&|PIPE|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1704|P|2.5.1"_$C(13)_"PID|1||310||PIPE^ONE"_$C(13)_$C(28,13)
 . . S F2=$C(11)_"MSH|^~\&|PIPE|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1705|P|2.5.1"_$C(13)_"PID|1||311||PIPE^TWO"_$C(13)
 . . W F1_F2,!
 . . R RAW:5
 . . R RAW2:5
 . . C DEV
 . U $P
 . N OK1,OK2 S (OK1,OK2)=0
 . S RWIRE=$$UNWRAP^SUN7MLLP(RAW) I RWIRE'="" K RESP,M D WIRE2LINES^SUN7MLLP(RWIRE,.RESP),PARSE^SUN7PARSE(.RESP,.M) I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S OK1=1
 . S RWIRE=$$UNWRAP^SUN7MLLP(RAW2) I RWIRE'="" K RESP,M D WIRE2LINES^SUN7MLLP(RWIRE,.RESP),PARSE^SUN7PARSE(.RESP,.M) I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S OK2=1
 . D EQ("tcp pipelined 2 frames both AA",OK1&OK2,1,.PASS,.FAIL)
 . H 0.1
 . D EQ("tcp pipelined server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; D. server idle-timeout exit (WAITTO=1, MAXMSGS=5, 0 frames sent -> exits cleanly)
 S PORT=12593
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,5,"ADT",1):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . F TICKS=1:1:50 Q:'$D(^SUN7("MLLP",PORT,"READY"))  H 0.05
 . D EQ("tcp server idle timeout exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; E. SUN7MONK edges: 1 turn, 8 turns (cyclic wraparound), and already-bound port failure
 S TURNS=$$DIALOGUE^SUN7MONK(1,12594,1)
 D EQ("monks 1-turn dialogue ok",TURNS,1,.PASS,.FAIL)
 S TURNS=$$DIALOGUE^SUN7MONK(8,12595,1)
 D EQ("monks 8-turn wraparound ok",TURNS,8,.PASS,.FAIL)
 S PORT=12596
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT",2):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . ; DIALOGUE clears ^SUN7("MLLP",PORT), then tries to bind -> fails fast and returns 0
 . S TURNS=$$DIALOGUE^SUN7MONK(2,PORT,1)
 . D EQ("monks bound-port fails cleanly with 0",TURNS,0,.PASS,.FAIL)
 . ; send 1 frame to clean up the holder server
 . K L,RESP
 . S L(1)="MSH|^~\&|HOLD|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1706|P|2.5.1",L(2)="PID|1||312||HOLDER^CLEAN"
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 . H 0.1
 ; F. invalid UTF-8 bytes (BADCHAR) survival + mid-rune UTF-8 TCP split (E2 98 + B8 = ☸)
 S PORT=12597
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT",5):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . S DEV="MLLPBADU"_$J
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":CHSET="M":NOWRAP):5:"SOCKET"
 . I $T U DEV W $ZCH(11)_"MSH|^~\&|BAD|CLI|A|B|20261216||ADT^A01|1707|P|2.5.1"_$ZCH(13)_"PID|1||313||"_$ZCH(255,254)_$ZCH(13,28,13) C DEV
 . H 0.1
 . S DEV="MLLPMIDU"_$J,RAW=""
 . O DEV:(CONNECT="127.0.0.1:"_PORT_":TCP":CHSET="M":DELIMITER=$ZCH(28,13):NOWRAP):5:"SOCKET"
 . I $T D
 . . U DEV
 . . W $ZCH(11)_"MSH|^~\&|MID|CLI|A|B|20261216||ADT^A01|1708|P|2.5.1"_$ZCH(13)_"PID|1||313||"_$ZCH(226,152)
 . . H 0.05
 . . W $ZCH(184)_$ZCH(13),!
 . . R RAW:5
 . . C DEV
 . U $P
 . D EQ("utf8 badchar survived + mid-rune reassembled",$G(^SUN7("BEING","313","NAME")),"☸",.PASS,.FAIL)
 . H 0.1
 . D EQ("utf8 deep server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 ; G. IPv6 dual-stack auto-bracketing (::ffff:127.0.0.1) + bad-host GETADDRINFO guard
 S PORT=12598
 D RESET^SUN7ADT
 K ^SUN7("MLLP",PORT)
 J SERVEBG^SUN7MLLP(PORT,1,"ADT",5):(OUTPUT="/dev/null":ERROR="/dev/null")
 S OK=$$WAITREADY^SUN7MLLP(PORT,100)
 I OK D
 . K L,RESP,M
 . S L(1)="MSH|^~\&|IPV6|CLI|śūnyatā7|OPENNESS|20261216||ADT^A01|1709|P|2.5.1"
 . S L(2)="PID|1||314||IPV6^DUALSTACK"
 . S OK=$$SEND^SUN7MLLP("::ffff:127.0.0.1",PORT,.L,.RESP)
 . D PARSE^SUN7PARSE(.RESP,.M)
 . D EQ("ipv6 dual-stack auto-bracket AA",OK&($$FIELD^SUN7PARSE(.M,"MSA",1)="AA"),1,.PASS,.FAIL)
 . H 0.1
 . D EQ("ipv6 server exited cleanly",$D(^SUN7("MLLP",PORT,"READY")),0,.PASS,.FAIL)
 K L,RESP
 S L(1)="MSH|^~\&|BADH|CLI|A|B|20261216||ADT^A01|1710|P|2.5.1"
 D EQ("ipv6/dns bad host returns 0 cleanly",$$SEND^SUN7MLLP("nonexistent.invalid",12598,.L,.RESP),0,.PASS,.FAIL)
 D RESET^SUN7ADT
 Q
 ;
ADTRACEW(ID,COUNT) ; background worker firing COUNT A08 notes onto shared MRN 500
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N K,L,ACK
 F K=1:1:COUNT D
 . K L,ACK
 . S L(1)="MSH|^~\&|RACE|W"_ID_"|śūnyatā7|OPENNESS|20261216||ADT^A08|R"_ID_"_"_K_"|P|2.5.1"
 . S L(2)="PID|1||500^^^RACE^MR"
 . S L(3)="NTE|1|L|worker "_ID_" note "_K
 . D HANDLE^SUN7ADT(.L,.ACK)
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
 ;
TRIGRACEW(ID,COUNT) ; background worker mutating ^SUN7 with triggers + TROLLBACKs
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N K,MRN
 S MRN="T"_ID
 F K=1:1:COUNT D
 . S ^SUN7("BEING",MRN,"LOC")="HALL-"_ID_"^MAT-"_K
 . I K#5=0 D
 . . TSTART ()
 . . S ^SUN7("BEING",MRN,"LOC")="MIRAGE^"_K
 . . TROLLBACK
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
 ;
RACECLI(PORT,ID) ; background MLLP client worker for concurrent race test
 N $ETRAP S $ETRAP="S $ECODE="""" S ^SUN7(""RACE"",$G(ID),""DONE"")=1 ZHALT 0"
 N L,RESP,M,OK
 S L(1)="MSH|^~\&|RACE|W"_ID_"|śūnyatā7|OPENNESS|20261216||ADT^A01|79"_ID_"|P|2.5.1||||||UNICODE UTF-8"
 S L(2)="PID|1||79"_ID_"^^^RACE^MR||MONK"_ID_"^CONCURRENT"
 S L(3)="NTE|1|L|concurrent worker "_ID
 S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.L,.RESP)
 I OK D
 . D PARSE^SUN7PARSE(.RESP,.M)
 . I $$FIELD^SUN7PARSE(.M,"MSA",1)="AA" S ^SUN7("RACE",ID,"OK")=1
 S ^SUN7("RACE",ID,"DONE")=1
 ZHALT 0
 Q
