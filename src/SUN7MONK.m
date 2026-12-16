SUN7MONK ; śūnyatā7 two monks dialogue over native mllp tcp sockets
 ; monk B runs as a yottadb JOB listener; monk A sends hl7 koan probes
 ;
 Q
 ;
DIALOGUE(TURNS,PORT,QUIET) ; run TURNS exchanges between monk A and monk B
 N T,REQ,RESP,OK,DONE,I,MSA,ZKO
 S TURNS=+$G(TURNS) I TURNS<1 S TURNS=6
 S PORT=+$G(PORT) I 'PORT S PORT=12576
 S QUIET=+$G(QUIET)
 K ^SUN7("MLLP",PORT)
 K ^SUN7("MONK")
 D RESET^SUN7ADT
 ;
 ; spawn monk B in a separate mumps process
 J SERVEBG^SUN7MLLP(PORT,TURNS,"MONK"):(OUTPUT="/dev/null":ERROR="/dev/null")
 I '$$WAITREADY^SUN7MLLP(PORT,100) D  Q 0
 . I 'QUIET U $P W "śūnyatā7 monks: monk B did not open port ",PORT,!
 ;
 I 'QUIET U $P W "śūnyatā7 two monks on :",PORT," (",TURNS," turns)",!
 S DONE=0
 F T=1:1:TURNS D
 . D PROBE(T,.REQ)
 . K RESP
 . S OK=$$SEND^SUN7MLLP("127.0.0.1",PORT,.REQ,.RESP)
 . I 'OK Q
 . S DONE=DONE+1
 . I $E($G(RESP($G(RESP))),1,3)="ZKO" S ^SUN7("MONK","LASTZKO")=RESP(RESP)
 . I 'QUIET D
 . . U $P
 . . W "  turn ",T,!
 . . W "    monk A -> ",$G(REQ(1)),!
 . . F I=2:1:$G(REQ) W "              ",REQ(I),!
 . . W "    monk B <- ",$G(RESP(2)),!
 . . F I=3:1:$G(RESP) W "              ",RESP(I),!
 ;
 ; allow monk B to finish clean socket close
 H 0.1
 I 'QUIET D
 . U $P
 . W !
 . D CENSUS^SUN7ADT
 Q DONE
 ;
PROBE(T,REQ) ; build turn T hl7 message sent by monk A
 N K
 K REQ
 S K=((T-1)#6)+1
 I K=1 D  Q
 . S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","ADT^A01","M"_T)
 . S REQ(2)="PID|1||108^^^COURTYARD^MR||CLOUD^MORNING||19700101|U|||12 CEDAR PATH"
 . S REQ(3)="PV1|1|I|WEST-HALL^MAT-1"
 . S REQ(4)="NTE|1|L|does a dog have a medical record number"
 . S REQ=4
 I K=2 D  Q
 . S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","ADT^A01","M"_T)
 . S REQ(2)="PID|1||216^^^COURTYARD^MR||WATER^MOON||19720504|U"
 . S REQ(3)="PV1|1|I|EAST-HALL^MAT-2"
 . S REQ(4)="NTE|1|L|brought a second cushion"
 . S REQ=4
 I K=3 D  Q
 . S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","ADT^A08","M"_T)
 . S REQ(2)="PID|1||108||||||||"""""
 . S REQ(3)="PV1|1|I|GARDEN^BENCH-1"
 . S REQ(4)="NTE|1|L|released the address, kept the cloud"
 . S REQ=4
 I K=4 D  Q
 . N D S D("F")="|",D("C")="☸",D("R")="~",D("E")="\",D("S")="&",D("T")=""
 . S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","ADT☸A21","M"_T,.D)
 . S REQ(2)="PID|1||108☸☸☸COURTYARD☸MR||CLOUD☸MORNING"
 . S REQ(3)="NTE|1|L|stepped into bardo with dharma delimiters"
 . S REQ=3
 I K=5 D  Q
 . S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","QRY^A19","M"_T)
 . S REQ(2)="QRD|20261216180000|R|I|Q"_T_"|||1^RD|108|DEM"
 . S REQ=2
 S REQ(1)=$$MSH^SUN7EMIT("MONK-A","COURTYARD","MONK-B","GATE","ADT^A40","M"_T)
 S REQ(2)="PID|1||108^^^COURTYARD^MR||CLOUD^MORNING"
 S REQ(3)="MRG|216"
 S REQ(4)="NTE|1|L|two monks turned out to be one puddle"
 S REQ=4
 Q
 ;
RESPOND(LINES,REPLY) ; monk B handler: run SUN7ADT and append a ZKO reflection
 N MSG,D,N,REF,EVT,TYPE
 D HANDLE^SUN7ADT(.LINES,.REPLY)
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 S TYPE=$$FIELD^SUN7PARSE(.MSG,"MSH",9,1)
 S EVT=$$FIELD^SUN7PARSE(.MSG,"MSH",9,2)
 S REF=$$REFLECT(TYPE,EVT)
 S N=$G(REPLY)+1
 S REPLY(N)="ZKO"_D("F")_"1"_D("F")_$$ESC^SUN7PARSE(REF,.D)
 S REPLY=N
 Q
 ;
REFLECT(TYPE,EVT) ; short monk B reflections keyed by message type/event
 I TYPE="QRY" Q "asking who is asking is already the answer"
 I EVT="A01" Q "the bell rang before the patient arrived"
 I EVT="A08" Q "letting go leaves no scar in ^SUN7"
 I EVT="A21" Q "gone for tea, cushion still warm"
 I EVT="A40" Q "two charts folded into one open sky"
 Q "mu"
