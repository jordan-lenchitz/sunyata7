SUN7TEST ; śūnyatā7 pure-mumps test suite
 ; zero external test runners, runs directly in yottadb
 ;
RUN ; execute all tests and exit non-zero on failure
 N PASS,FAIL
 U $P:(NOWRAP)
 S PASS=0,FAIL=0
 W "śūnyatā7 test suite (chset=",$ZCHSET,")",!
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
 W !,"results: ",PASS," passed, ",FAIL," failed",!
 I FAIL>0 S $ZSTATUS="",$ECODE="" ZHALT 1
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
 ; re-delimit to standard ^ and re-parse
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
 ; now A08: keep PID-5 open (||), release PID-11 (|""|), update PV1-3
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A08|101|P|2.5.1"
 ; PID-11 is explicit release ""; PID-5 is open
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
 ; admit second being 216
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|102|P|2.5.1"
 S L(2)="PID|1||216^^^WARD^MR||PINE^WIND"
 S L(3)="PV1|1|I|GARDEN^BENCH-1"
 D HANDLE^SUN7ADT(.L,.ACK)
 ; A21 bardo on 108
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A21|103|P|2.5.1"
 S L(2)="PID|1||108"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a21 bardo status",$G(^SUN7("BEING","108","STATUS")),"BARDO",.PASS,.FAIL)
 D EQ("a21 bed still held",$G(^SUN7("BEING","108","LOC")),"WARD-2^BED-B",.PASS,.FAIL)
 ; A22 return
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A22|104|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a22 returned",$G(^SUN7("BEING","108","STATUS")),"ACTIVE",.PASS,.FAIL)
 ; A17 swap 108 and 216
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
 ; link 108 and 216
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A24|106|P|2.5.1"
 S L(2)="PID|1||108"
 S L(3)="PID|2||216"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a24 link 108->216",$G(^SUN7("BEING","108","LINK","216")),1,.PASS,.FAIL)
 D EQ("a24 link 216->108",$G(^SUN7("BEING","216","LINK","108")),1,.PASS,.FAIL)
 ; unlink
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A37|107|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a37 unlinked",$D(^SUN7("BEING","108","LINK","216")),0,.PASS,.FAIL)
 ; add a note to 216, then A40 merge 216 into 108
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
 ; A11 cancel admit
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A11|110|P|2.5.1"
 D HANDLE^SUN7ADT(.L,.ACK)
 D EQ("a11 removed",$D(^SUN7("BEING","108")),0,.PASS,.FAIL)
 ; missing PID-3 -> AE + ERR
 K L
 S L(1)="MSH|^~\&|TEST|WARD|śūnyatā7|OPENNESS|20261216||ADT^A01|111|P|2.5.1"
 S L(2)="PID|1||||NAMELESS"
 D HANDLE^SUN7ADT(.L,.ACK)
 D PARSE^SUN7PARSE(.ACK,.AM)
 D EQ("missing mrn AE",$$FIELD^SUN7PARSE(.AM,"MSA",1),"AE",.PASS,.FAIL)
 D EQ("missing mrn ERR loc",$$FIELD^SUN7PARSE(.AM,"ERR",2),"PID^1^3",.PASS,.FAIL)
 ; unknown message type -> AR mu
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
 ; self-observing obx
 D OBXSELF^SUN7KOAN(.OUT)
 D PARSE^SUN7PARSE(.OUT,.M)
 D EQ("obxself msg type",$$FIELD^SUN7PARSE(.M,"MSH",9,1),"ORU",.PASS,.FAIL)
 D EQ("obxself first obx is header",$$FIELD^SUN7PARSE(.M,"OBX",5)["SUN7KOAN",1,.PASS,.FAIL)
 Q
