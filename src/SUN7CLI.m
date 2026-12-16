SUN7CLI ; śūnyatā7 command-line interface
 ; pure mumps entrypoint invoked by bin/sunyata7
 ;
START ; dispatch based on $ZCMDLINE
 N CMD,ARG1,ARG2,REST,N
 U $P:(NOWRAP)
 S CMD=$$LOWER($P($ZCMDLINE," ",1))
 S ARG1=$P($ZCMDLINE," ",2)
 S ARG2=$P($ZCMDLINE," ",3)
 S REST=$P($ZCMDLINE," ",2,99)
 I (CMD="")!(CMD="help")!(CMD="-h")!(CMD="--help") D USAGE Q
 I CMD="test" D RUN^SUN7TEST Q
 I CMD="test-unit" D UNIT^SUN7TEST Q
 I CMD="test-net" D NET^SUN7TEST Q
 I CMD="fuzz" D  Q
 . N OK S OK=$$RUN^SUN7FUZZ(ARG1,ARG2,0)
 I CMD="parse" D CMDparse Q
 I CMD="redelimit" D CMDredel(REST) Q
 I CMD="adt" D CMDadt Q
 I CMD="census" D CENSUS^SUN7ADT Q
 I CMD="tetra" D SHOW^SUN7CAT($S(REST'="":REST,1:"^SUN7")) Q
 I CMD="merge-all" D  Q
 . S N=$$MERGEALL^SUN7ADT()
 . W "śūnyatā7: collapsed ",N," being(s) into mrn 0",!
 I CMD="reset" D RESET^SUN7ADT W "śūnyatā7: census released",! Q
 I CMD="serve" D SERVE^SUN7MLLP(ARG1,ARG2,0,"ADT") Q
 I CMD="send" D CMDsend(ARG1,ARG2) Q
 I CMD="monks" D  Q
 . N DONE S DONE=$$DIALOGUE^SUN7MONK(ARG1,ARG2,0)
 I CMD="meta" D CMDmeta(ARG1,$P($ZCMDLINE," ",3,99)) Q
 I CMD="trig" D CMDtrig(ARG1) Q
 I CMD="outbox" D OUTBOX^SUN7TRIG Q
 I CMD="koan" D CMDkoan(ARG1,$P($ZCMDLINE," ",3,99)) Q
 W "śūnyatā7: unknown command '",CMD,"'",!
 D USAGE
 Q
 ;
USAGE ; print concise usage
 W "śūnyatā7 (pure mumps hl7 v2)",!
 W "  sunyata7 test                   run full pure-mumps test suite",!
 W "  sunyata7 test-unit              run unit, utf-8 stress, and edge tests",!
 W "  sunyata7 test-net               run live loopback mllp and monks tests",!
 W "  sunyata7 fuzz [count] [seed]    property fuzzing (default 888 messages)",!
 W "  sunyata7 parse                  parse hl7 from stdin and show openness states",!
 W "  sunyata7 redelimit <char>       re-emit hl7 from stdin with new component delimiter",!
 W "  sunyata7 adt                    process adt or qry message from stdin and emit ack",!
 W "  sunyata7 census                 inspect ^SUN7 beings and $DATA tetralemma states",!
 W "  sunyata7 tetra [root]           walk ^SUN7 tree via $ORDER with $DATA states",!
 W "  sunyata7 merge-all              collapse all beings into mrn 0",!
 W "  sunyata7 reset                  release ^SUN7 census",!
 W "  sunyata7 serve [port] [max]     native mllp tcp listener (default :2575)",!
 W "  sunyata7 send [host] [port]     send stdin over mllp and print unwrapped ack",!
 W "  sunyata7 monks [turns] [port]   two mumps JOB processes debating over mllp",!
 W "  sunyata7 meta [measure <txt>]   zshow soul snapshot or utf-8 $L/$ZL/$ZWIDTH triad",!
 W "  sunyata7 trig <subcmd>          install | remove | status | demo ($ZTRIGGER karma)",!
 W "  sunyata7 outbox                 print trigger-emitted hl7 messages",!
 W "  sunyata7 koan <mode> [arg]      self | verify-self | drop | drift | dissolve |",!
 W "                                  zcorpse | nest | unnest | math",!
 Q
 ;
READIN(LINES) ; read lines from stdin until EOF
 N I,L,DONE
 K LINES
 S I=0,DONE=0
 U $P:(NOECHO)
 F  D  Q:DONE
 . R L
 . I $ZEOF,L="" S DONE=1 Q
 . S L=$$STRIPCR^SUN7PARSE(L)
 . I L'="" S I=I+1,LINES(I)=L
 . I $ZEOF S DONE=1
 Q
 ;
CMDparse ; parse stdin and show segments, fields, openness states, and $DATA
 N LINES,MSG,SI,SEG,FI,MAXF,ST,VAL
 D READIN(.LINES)
 D PARSE^SUN7PARSE(.LINES,.MSG)
 W "śūnyatā7 parse (",+$G(MSG("COUNT"))," segments)",!
 W "  delims: field=",MSG("DELIM","F")," comp=",MSG("DELIM","C")," rep=",MSG("DELIM","R")," esc=",MSG("DELIM","E")," sub=",MSG("DELIM","S"),!
 S SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . S SEG=MSG("SEG",SI)
 . W "  [",SI,"] ",SEG," ",$$DESCR^SUN7PARSE($D(MSG("SEG",SI))),!
 . S MAXF=+$G(MSG("SEG",SI,"MAXF"))
 . F FI=1:1:MAXF D
 . . S ST=$G(MSG("SEG",SI,FI,"STATE"),"O")
 . . S VAL=$G(MSG("SEG",SI,FI))
 . . W "      ",SEG,"-",FI," [",ST,"]"
 . . I ST="A" W " ",VAL
 . . E  I ST="R" W " """" (released)"
 . . E  W " (open)"
 . . W !
 Q
 ;
CMDredel(COMP) ; re-emit stdin with a new component delimiter
 N LINES,OUT,I
 I COMP="" S COMP="☸"
 D READIN(.LINES)
 D REDELIM^SUN7EMIT(.LINES,COMP,.OUT)
 F I=1:1:$G(OUT) W OUT(I),!
 Q
 ;
CMDadt ; process stdin through non-dual ADT / QRY engine and emit reply
 N LINES,ACKOUT,I
 D READIN(.LINES)
 D HANDLE^SUN7ADT(.LINES,.ACKOUT)
 F I=1:1:$G(ACKOUT) W ACKOUT(I),!
 Q
 ;
CMDsend(HOST,PORT) ; send stdin over MLLP and print reply
 N LINES,REPLY,OK,I
 I HOST="" S HOST="127.0.0.1"
 I +PORT=0 S PORT=2575
 D READIN(.LINES)
 S OK=$$SEND^SUN7MLLP(HOST,PORT,.LINES,.REPLY)
 I 'OK W "śūnyatā7 send: no reply from ",HOST,":",PORT,! S $ZSTATUS="",$ECODE="" ZHALT 1
 F I=1:1:$G(REPLY) W REPLY(I),!
 Q
 ;
CMDkoan(MODE,ARG) ; run a koan filter or generator
 N LINES,OUT,I,OK,REP
 S MODE=$$LOWER(MODE)
 I MODE="drop" D  Q
 . D READIN(.LINES)
 . D DROPPIPE^SUN7KOAN(.LINES,.OUT,$S(ARG'="":ARG,1:"PID"))
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="drift" D  Q
 . D READIN(.LINES)
 . D DRIFT^SUN7KOAN(.LINES,.OUT,ARG)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="dissolve" D  Q
 . D READIN(.LINES)
 . D DISSOLVE^SUN7KOAN(.LINES,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="zcorpse" D  Q
 . D READIN(.LINES)
 . D ZCORPSE^SUN7KOAN(.LINES,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="nest" D  Q
 . D READIN(.LINES)
 . D NEST^SUN7KOAN(.LINES,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="unnest" D  Q
 . D READIN(.LINES)
 . D UNNEST^SUN7KOAN(.LINES,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="math" D  Q
 . D ZMATH^SUN7KOAN(ARG,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 I MODE="verify-self" D  Q
 . S OK=$$VERIFYSELF^SUN7KOAN(.REP)
 . W "śūnyatā7 ",REP,!
 . I 'OK S $ZSTATUS="",$ECODE="" ZHALT 1
 D OBXSELF^SUN7KOAN(.OUT)
 F I=1:1:$G(OUT) W OUT(I),!
 Q
 ;
CMDmeta(SUB,ARG) ; emit ZSHOW soul snapshot or UTF-8 triad
 N OUT,I
 S SUB=$$LOWER(SUB)
 I SUB="measure" D  Q
 . D MEASURE^SUN7META(ARG,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 D SNAP^SUN7META(.OUT)
 F I=1:1:$G(OUT) W OUT(I),!
 Q
 ;
CMDtrig(SUB) ; manage $ZTRIGGER automatic karma on ^SUN7("BEING",*,*)
 N OK
 S SUB=$$LOWER(SUB)
 I SUB="install" S OK=$$INSTALL^SUN7TRIG(0) Q
 I SUB="remove" S OK=$$REMOVE^SUN7TRIG(0) Q
 I SUB="status" D STATUS^SUN7TRIG Q
 I SUB="demo" D DEMO^SUN7TRIG Q
 W "śūnyatā7 trig: use install | remove | status | demo",!
 Q
 ;
LOWER(S) ; ascii lowercase
 Q $TR(S,"ABCDEFGHIJKLMNOPQRSTUVWXYZ","abcdefghijklmnopqrstuvwxyz")
