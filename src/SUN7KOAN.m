SUN7KOAN ; śūnyatā7 dada koan filters, z-segments, batch nesting, and math koan
 ; pure mumps: observer equals observed
 ;
 Q
 ;
DROPPIPE(LINES,OUT,TARGET) ; drop one field delimiter in a segment, shifting reality
 N MSG,D,SI,SEG,RAW,POS,F,CNT,DONE
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 S F=D("F"),CNT=0,DONE=0
 S TARGET=$G(TARGET,"PID")
 S SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . S SEG=MSG("SEG",SI)
 . S RAW=MSG("SEG",SI,"RAW")
 . I 'DONE,SEG=TARGET D
 . . S POS=$F(RAW,F)
 . . I POS S POS=$F(RAW,F,POS)
 . . I POS S RAW=$E(RAW,1,POS-2)_$E(RAW,POS,$L(RAW)),DONE=1
 . S CNT=CNT+1
 . S OUT(CNT)=RAW
 I DONE D
 . S CNT=CNT+1
 . S OUT(CNT)="NTE"_F_"1"_F_"L"_F_"one boundary slipped in "_TARGET_" and all fields shifted left"
 S OUT=CNT
 Q
 ;
OBXSELF(OUT) ; emit this routine itself as an ORU^R01 clinical observation
 N D,I,LINE,CNT
 K OUT
 D FILLDELIM^SUN7EMIT(.D)
 S OUT(1)=$$MSH^SUN7EMIT("śūnyatā7","SELF","śūnyatā7","SELF","ORU^R01","",.D)
 S OUT(2)="PID|1||0^^^śūnyatā7^MR||OBSERVER^OBSERVED"
 S OUT(3)="OBR|1||SELF|MUMPS^ROUTINE SOURCE"
 S CNT=3
 F I=1:1 S LINE=$T(+I^SUN7KOAN) Q:LINE=""  D
 . S CNT=CNT+1
 . S OUT(CNT)="OBX|"_I_"|TX|LINE^"_I_"||"_$$ESC^SUN7PARSE(LINE,.D)_"||||||F"
 S OUT=CNT
 Q
 ;
VERIFYSELF(REPORT) ; emit OBXSELF, parse back, compare every line with live $TEXT
 N OUT,MSG,SI,LN,LIVE,GOT,OK,TOTAL
 D OBXSELF(.OUT)
 D PARSE^SUN7PARSE(.OUT,.MSG)
 S OK=1,TOTAL=0,SI=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . Q:$G(MSG("SEG",SI))'="OBX"
 . S LN=+$G(MSG("SEG",SI,1))
 . S GOT=$G(MSG("SEG",SI,5))
 . S LIVE=$T(+LN^SUN7KOAN)
 . S TOTAL=TOTAL+1
 . I GOT'=LIVE S OK=0
 ; confirm no extra lines exist beyond TOTAL
 I $T(+(TOTAL+1)^SUN7KOAN)'="" S OK=0
 S REPORT="verified "_TOTAL_" lines: "_$S(OK:"observer equals observed",1:"drift detected")
 Q OK
 ;
ZKO(LINES,OUT,TEXT) ; append a custom ZKO koan segment to any hl7 message
 N MSG,D,I,CNT
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 S CNT=0,I=0
 F  S I=$O(MSG("SEG",I)) Q:'I  S CNT=CNT+1,OUT(CNT)=MSG("SEG",I,"RAW")
 I $G(TEXT)="" S TEXT="no delimiter stands alone"
 S CNT=CNT+1
 S OUT(CNT)="ZKO"_D("F")_"1"_D("F")_$$ESC^SUN7PARSE(TEXT,.D)
 S OUT=CNT
 Q
 ;
DRIFT(LINES,OUT,STEPS) ; hop message across interdependent delimiter worlds
 N CUR,NEXT,H,MSG,D
 K OUT
 M CUR=LINES
 S STEPS=+$G(STEPS) I STEPS<1 S STEPS=3
 F H=1:1:STEPS D
 . D PARSE^SUN7PARSE(.CUR,.MSG)
 . D WORLD(H,.D)
 . D EMIT^SUN7EMIT(.MSG,.NEXT,.D)
 . K CUR M CUR=NEXT
 M OUT=CUR
 Q
 ;
WORLD(IDX,D) ; delimiter worlds cycled by DRIFT
 N W
 K D
 S W=((IDX-1)#4)+1
 I W=1 S D("F")="|",D("C")="☸",D("R")="~",D("E")="\",D("S")="&",D("T")="" Q
 I W=2 S D("F")="│",D("C")="☸",D("R")="〜",D("E")="╲",D("S")="＆",D("T")="" Q
 I W=3 S D("F")="!",D("C")="@",D("R")="#",D("E")="%",D("S")=":",D("T")="" Q
 S D("F")="|",D("C")="^",D("R")="~",D("E")="\",D("S")="&",D("T")=""
 Q
 ;
DISSOLVE(LINES,OUT) ; relax component and repetition boundaries into spaces
 N MSG,D,SI,SEG,MAXF,FI,LINE,VAL
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 K OUT
 S SI=0,OUT=0
 F  S SI=$O(MSG("SEG",SI)) Q:'SI  D
 . S SEG=MSG("SEG",SI)
 . I SEG="MSH" S OUT=OUT+1,OUT(OUT)="MSH|   \|"_$$FIELD^SUN7PARSE(.MSG,"MSH",3)_"|"_$$FIELD^SUN7PARSE(.MSG,"MSH",4)_"|DISSOLVED|OPENNESS" Q
 . S MAXF=+$G(MSG("SEG",SI,"MAXF"))
 . S LINE=SEG
 . F FI=1:1:MAXF D
 . . S VAL=$G(MSG("SEG",SI,FI))
 . . I VAL="""""" S VAL=""
 . . S VAL=$TR(VAL,D("C")_D("R")_D("S"),"   ")
 . . S LINE=LINE_$S(VAL'="":" "_VAL,1:"")
 . S OUT=OUT+1,OUT(OUT)=LINE
 Q
 ;
ZCORPSE(LINES,OUT) ; append dada Z-segment exquisite corpse (ZKO, ZDA, ZTE, ZBG, ZZZ)
 N MSG,D,F,I,CNT,ROU,LN,SNIP,PREV,ME
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 S F=D("F"),CNT=0,I=0
 F  S I=$O(MSG("SEG",I)) Q:'I  S CNT=CNT+1,OUT(CNT)=MSG("SEG",I,"RAW")
 ;
 S PREV=$G(^SUN7("ZCORPSE","LAST"))
 S ME=$$FIELD^SUN7PARSE(.MSG,"NTE",3)
 I ME="" S ME=$$FIELD^SUN7PARSE(.MSG,"PID",5)
 I ME="" S ME="anonymous breeze"
 S ^SUN7("ZCORPSE","LAST")=ME
 S I=$I(^SUN7("ZCORPSE","SEQ"))
 ;
 S ROU=$P("SUN7PARSE,SUN7ADT,SUN7KOAN,SUN7CAT",",",((I-1)#4)+1)
 S LN=((I*7)#18)+1
 S SNIP=""
 N TRY F TRY=0:1:20 D  Q:SNIP'=""
 . N CAND S CAND=$TR($T(@("+"_(LN+TRY)_"^"_ROU)),$C(9)," ")
 . I ($L($TR(CAND," ;Q",""))>4) S SNIP=CAND,LN=LN+TRY
 I SNIP="" S SNIP=ROU_" rests silent"
 ;
 S CNT=CNT+1,OUT(CNT)="ZKO"_F_"1"_F_$$ESC^SUN7PARSE("a boundary appears only when two sides agree",.D)
 S CNT=CNT+1,OUT(CNT)="ZDA"_F_"1"_F_ROU_"+"_LN_F_$$ESC^SUN7PARSE(SNIP,.D)
 S CNT=CNT+1,OUT(CNT)="ZTE"_F_"1"_F_"oolong"_F_"84C"_F_$$ESC^SUN7PARSE($S(PREV'="":"prior echo: "_PREV,1:"first cup of the morning"),.D)
 S CNT=CNT+1,OUT(CNT)="ZBG"_F_"1"_F_"DR. SMITH IS PLAYING GOLF"
 S CNT=CNT+1,OUT(CNT)="ZZZ"_F_"1"_F_"the ward hums at 60hz"
 S OUT=CNT
 Q
 ;
NEST(LINES,OUT) ; wrap hl7 message in FHS -> BHS -> payload -> BTS -> FTS
 N MSG,D,F,ENC,TS,I,CNT
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 D FILLDELIM^SUN7EMIT(.D)
 S F=D("F")
 S ENC=D("C")_D("R")_D("E")_D("S")_$G(D("T"))
 S TS=$$NOW^SUN7EMIT()
 K OUT
 S CNT=0
 S CNT=CNT+1,OUT(CNT)="FHS"_F_ENC_F_"śūnyatā7"_F_"ARCHIVE"_F_"SANGHA"_F_"NOW"_F_TS_F_F_"bureaucratic outer shell"
 S CNT=CNT+1,OUT(CNT)="BHS"_F_ENC_F_"śūnyatā7"_F_"BATCH"_F_"SANGHA"_F_"NOW"_F_TS_F_F_"inner envelope"
 S I=0
 F  S I=$O(MSG("SEG",I)) Q:'I  S CNT=CNT+1,OUT(CNT)=MSG("SEG",I,"RAW")
 S CNT=CNT+1,OUT(CNT)="BTS"_F_"1"_F_"one message folded inside"
 S CNT=CNT+1,OUT(CNT)="FTS"_F_"1"_F_"one batch folded inside"
 S OUT=CNT
 Q
 ;
UNNEST(LINES,OUT) ; peel FHS/BHS/BTS/FTS envelopes down to the core hl7 message
 N I,L,SEG,CNT
 K OUT
 S CNT=0,I=0
 F  S I=$O(LINES(I)) Q:'I  D
 . S L=$$STRIPCR^SUN7PARSE(LINES(I))
 . Q:L=""
 . S SEG=$E(L,1,3)
 . Q:(SEG="FHS")!(SEG="BHS")!(SEG="BTS")!(SEG="FTS")
 . S CNT=CNT+1,OUT(CNT)=L
 S OUT=CNT
 Q
 ;
ZMATH(EXPR,OUT) ; evaluate EXPR with mumps left-to-right non-precedence and emit ZMA
 N VAL,D,F
 K OUT
 I $G(EXPR)="" S EXPR="1+2*3"
 S VAL=$$EVALM(EXPR)
 D FILLDELIM^SUN7EMIT(.D)
 S F=D("F")
 S OUT(1)=$$MSH^SUN7EMIT("śūnyatā7","CUSHION","SANGHA","NOW","ZMA","",.D)
 S OUT(2)="ZMA"_F_"1"_F_$$ESC^SUN7PARSE(EXPR,.D)_F_VAL_F_"all operators sit on the same cushion"
 S OUT=2
 Q
 ;
EVALM(EXPR) ; safely evaluate simple arithmetic left-to-right in mumps
 N CLEAN,OK,I,CH,RES
 S CLEAN=$TR(EXPR," ","")
 I CLEAN="" Q "MU"
 S OK=1
 F I=1:1:$L(CLEAN) D
 . S CH=$E(CLEAN,I)
 . I "0123456789.+-*/#\()"'[CH S OK=0
 I 'OK Q "MU"
 ; guard against error (e.g. divide by zero or malformed syntax)
 N $ETRAP S $ETRAP="S $ECODE="""",RES=""MU"" Q:$Q ""MU"" Q"
 S RES=""
 X "S RES="_CLEAN
 Q RES
