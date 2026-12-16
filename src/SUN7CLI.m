SUN7CLI ; śūnyatā7 command-line interface
 ; pure mumps entrypoint invoked by bin/sunyata7
 ;
START ; dispatch based on $ZCMDLINE
 N CMD,ARG1,LINES,OUT,I,N
 U $P:(NOWRAP)
 S CMD=$$LOWER($P($ZCMDLINE," ",1))
 S ARG1=$P($ZCMDLINE," ",2,99)
 I (CMD="")!(CMD="help")!(CMD="-h")!(CMD="--help") D USAGE Q
 I CMD="test" D RUN^SUN7TEST Q
 I CMD="parse" D CMDparse Q
 I CMD="redelimit" D CMDredel(ARG1) Q
 I CMD="adt" D CMDadt Q
 I CMD="census" D CENSUS^SUN7ADT Q
 I CMD="merge-all" D  Q
 . S N=$$MERGEALL^SUN7ADT()
 . W "śūnyatā7: collapsed ",N," being(s) into mrn 0",!
 I CMD="reset" D RESET^SUN7ADT W "śūnyatā7: census released",! Q
 I CMD="koan" D CMDkoan(ARG1) Q
 W "śūnyatā7: unknown command '",CMD,"'",!
 D USAGE
 Q
 ;
USAGE ; print concise usage
 W "śūnyatā7 (pure mumps hl7 v2)",!
 W "  sunyata7 test               run pure-mumps test suite",!
 W "  sunyata7 parse              parse hl7 from stdin and show openness states",!
 W "  sunyata7 redelimit <char>   re-emit hl7 from stdin with new component delimiter",!
 W "  sunyata7 adt                process adt message from stdin and emit ack",!
 W "  sunyata7 census             inspect ^SUN7 beings and $DATA tetralemma states",!
 W "  sunyata7 merge-all          collapse all beings into mrn 0",!
 W "  sunyata7 reset              release ^SUN7 census",!
 W "  sunyata7 koan [self|drop]   emit self-observing obx or drop a pipe from stdin",!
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
CMDadt ; process stdin through non-dual ADT engine and emit ACK
 N LINES,ACKOUT,I
 D READIN(.LINES)
 D HANDLE^SUN7ADT(.LINES,.ACKOUT)
 F I=1:1:$G(ACKOUT) W ACKOUT(I),!
 Q
 ;
CMDkoan(MODE) ; run a koan generator
 N LINES,OUT,I
 S MODE=$$LOWER(MODE)
 I MODE="drop" D  Q
 . D READIN(.LINES)
 . D DROPPIPE^SUN7KOAN(.LINES,.OUT)
 . F I=1:1:$G(OUT) W OUT(I),!
 D OBXSELF^SUN7KOAN(.OUT)
 F I=1:1:$G(OUT) W OUT(I),!
 Q
 ;
LOWER(S) ; ascii lowercase
 Q $TR(S,"ABCDEFGHIJKLMNOPQRSTUVWXYZ","abcdefghijklmnopqrstuvwxyz")
