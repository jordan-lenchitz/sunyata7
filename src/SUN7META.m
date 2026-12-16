SUN7META ; śūnyatā7 zshow soul snapshot, utf-8 triad, and eightfold bitstring
 ; pure yottadb mumps: emits the live process itself as an ORU^R01 report
 ;
 Q
 ;
SNAP(OUT) ; capture ZSHOW "VSLID" and serialize process vitals as ORU^R01
 N D,Z,CNT,I,IDX,BITS,BITCNT,STMAX
 K OUT
 D FILLDELIM^SUN7EMIT(.D)
 ZSHOW "VSLID":Z
 S BITS=$ZBITSTR(8,1)
 S BITCNT=$ZBITCOUNT(BITS)
 ;
 S OUT(1)=$$MSH^SUN7EMIT("śūnyatā7","SELF","śūnyatā7","SELF","ORU^R01","",.D)
 S OUT(2)="PID|1||"_$J_"^^^śūnyatā7^PID||PROCESS^LIVE"
 S OUT(3)="OBR|1||"_$J_"|ZSHOW^RUNTIME VITALS"
 S CNT=3
 ;
 D ADDOBX(.OUT,.CNT,"ZYRELEASE",$ZYRELEASE,.D)
 D ADDOBX(.OUT,.CNT,"ZVERSION",$ZVERSION,.D)
 D ADDOBX(.OUT,.CNT,"ZCHSET",$ZCHSET,.D)
 D ADDOBX(.OUT,.CNT,"ZUT",$ZUT,.D)
 D ADDOBX(.OUT,.CNT,"ZPOS",$ZPOS,.D)
 D ADDOBX(.OUT,.CNT,"ZLEVEL",$ZLEVEL,.D)
 D ADDOBX(.OUT,.CNT,"TLEVEL",$TLEVEL,.D)
 D ADDOBX(.OUT,.CNT,"ZROUTINES",$ZROUTINES,.D)
 D ADDOBX(.OUT,.CNT,"ZSHOW_I_COUNT",+$O(Z("I",""),-1),.D)
 D ADDOBX(.OUT,.CNT,"ZSHOW_V_COUNT",+$O(Z("V",""),-1),.D)
 D ADDOBX(.OUT,.CNT,"ZSHOW_D_COUNT",+$O(Z("D",""),-1),.D)
 D ADDOBX(.OUT,.CNT,"ZSHOW_L_COUNT",+$O(Z("L",""),-1),.D)
 ;
 ; live call stack frames from ZSHOW "S"
 S STMAX=+$O(Z("S",""),-1)
 F I=1:1:STMAX D
 . D ADDOBX(.OUT,.CNT,"STACK_"_I,$G(Z("S",I)),.D)
 ;
 ; eightfold path bitstring via $ZBITSTR / $ZBITCOUNT
 S CNT=CNT+1
 S OUT(CNT)="ZBT|1|EIGHTFOLD|"_BITCNT_"|8|all eight factors set via $ZBITSTR"
 S OUT=CNT
 Q
 ;
MEASURE(TEXT,OUT) ; emit $LENGTH, $ZLENGTH, and $ZWIDTH triad for TEXT as ORU^R01
 N D,CNT,LC,LB,LW
 K OUT
 I $G(TEXT)="" S TEXT="無我"
 D FILLDELIM^SUN7EMIT(.D)
 S LC=$L(TEXT)
 S LB=$ZL(TEXT)
 S LW=$ZWIDTH(TEXT)
 ;
 S OUT(1)=$$MSH^SUN7EMIT("śūnyatā7","MEASURE","SANGHA","NOW","ORU^R01","",.D)
 S OUT(2)="PID|1||0^^^śūnyatā7^MR||UTF8^TRIAD"
 S OUT(3)="OBR|1||TRIAD|UTF8^THREE LENSES"
 S CNT=3
 D ADDOBX(.OUT,.CNT,"TEXT",TEXT,.D)
 D ADDOBX(.OUT,.CNT,"CHARS_$L",LC,.D)
 D ADDOBX(.OUT,.CNT,"BYTES_$ZL",LB,.D)
 D ADDOBX(.OUT,.CNT,"COLS_$ZWIDTH",LW,.D)
 S OUT=CNT
 Q
 ;
ADDOBX(OUT,CNT,CODE,VAL,D) ; append one OBX segment
 S CNT=CNT+1
 S OUT(CNT)="OBX|"_(CNT-3)_"|ST|"_CODE_"^YOTTADB||"_$$ESC^SUN7PARSE(VAL,.D)_"||||||F"
 Q
