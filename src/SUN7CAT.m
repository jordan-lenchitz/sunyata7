SUN7CAT ; śūnyatā7 catuskoti $DATA tree explorer
 ; walks any mumps global or local tree via recursive $ORDER
 ; reveals every node state: 0 unarisen, 1 leaf, 10 interbeing, 11 woven
 ;
 Q
 ;
SHOW(ROOT) ; print annotated utf-8 tree for ROOT (defaults to ^SUN7)
 N OUT,I
 I $G(ROOT)="" S ROOT="^SUN7"
 D TREE(ROOT,.OUT)
 F I=1:1:$G(OUT) W OUT(I),!
 Q
 ;
TREE(ROOT,OUT) ; build OUT(1..n) lines for ROOT
 N DVAL,CNT,VAL
 N $ETRAP S $ETRAP="S $ECODE="""",OUT(1)=ROOT_"" (invalid reference)"",OUT=1 Q"
 K OUT
 S CNT=0
 S DVAL=$D(@ROOT)
 S VAL=$S((DVAL=1)!(DVAL=11):" = "_$$FMTVAL(@ROOT),1:"")
 S CNT=CNT+1
 S OUT(CNT)=ROOT_" "_$$DESCR^SUN7PARSE(DVAL)_VAL
 I (DVAL=10)!(DVAL=11) D WALK(ROOT,"",.OUT,.CNT)
 S OUT=CNT
 Q
 ;
WALK(BASE,PREFIX,OUT,CNT) ; recursively traverse subscripts under BASE
 N SUB,NEXT,CHILD,DVAL,CONN,NEXTPRE,VAL
 S SUB=""
 F  S SUB=$O(@BASE@(SUB)) Q:SUB=""  D
 . S NEXT=$O(@BASE@(SUB))
 . S CONN=$S(NEXT="":"└── ",1:"├── ")
 . S NEXTPRE=PREFIX_$S(NEXT="":"    ",1:"│   ")
 . S CHILD=$$CHILDREF(BASE,SUB)
 . S DVAL=$D(@CHILD)
 . S VAL=$S((DVAL=1)!(DVAL=11):" = "_$$FMTVAL(@CHILD),1:"")
 . S CNT=CNT+1
 . S OUT(CNT)=PREFIX_CONN_$$FMTSUB(SUB)_" "_$$DESCR^SUN7PARSE(DVAL)_VAL
 . I (DVAL=10)!(DVAL=11) D WALK(CHILD,NEXTPRE,.OUT,.CNT)
 Q
 ;
CHILDREF(BASE,SUB) ; build valid mumps subscript reference from BASE and SUB
 N QSUB
 S QSUB=$$FMTSUB(SUB)
 I BASE["(" Q $E(BASE,1,$L(BASE)-1)_","_QSUB_")"
 Q BASE_"("_QSUB_")"
 ;
FMTSUB(S) ; quote string subscripts, keep canonical numbers bare
 I +S=S,S'="" Q S
 Q """"_$$ESCQ(S)_""""
 ;
ESCQ(S) ; double quotes inside mumps string literal
 N OUT,I,CH
 S OUT=""
 F I=1:1:$L(S) S CH=$E(S,I),OUT=OUT_$S(CH="""":"""""",1:CH)
 Q OUT
 ;
FMTVAL(V) ; render node value safely on one line
 N CLEAN
 S CLEAN=$TR(V,$C(13,10),"  ")
 I $L(CLEAN)>72 S CLEAN=$E(CLEAN,1,69)_"..."
 Q """"_CLEAN_""""
