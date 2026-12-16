SUN7KOAN ; śūnyatā7 dada koan filters and self-observing obx
 ; pure mumps: observer equals observed
 ;
 Q
 ;
DROPPIPE(LINES,OUT,TARGET) ; drop one field delimiter in a segment, shifting reality
 N MSG,D,SI,SEG,RAW,POS,F,CNT,DONE,NTE
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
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
ZKO(LINES,OUT,TEXT) ; append a custom ZKO koan segment to any hl7 message
 N MSG,D,I,CNT
 D PARSE^SUN7PARSE(.LINES,.MSG)
 M D=MSG("DELIM")
 S CNT=0,I=0
 F  S I=$O(MSG("SEG",I)) Q:'I  S CNT=CNT+1,OUT(CNT)=MSG("SEG",I,"RAW")
 I $G(TEXT)="" S TEXT="no delimiter stands alone"
 S CNT=CNT+1
 S OUT(CNT)="ZKO"_D("F")_"1"_D("F")_$$ESC^SUN7PARSE(TEXT,.D)
 S OUT=CNT
 Q
