Definir alfa CodOpe;
Definir alfa aCurPri;
Definir alfa aMsgRet;
Definir alfa aVlrDis;
Definir alfa aVlrPar;
Definir alfa aVlrAtu;
Definir alfa aSldDis;
Definir alfa aEnter;
Definir Funcao CalculaVencimento2();

  se ((CodOpe="AntesInserir") ou (CodOpe="AntesAlterar")){
        
    CalculaVencimento2();
    E120PAR_HorGer = HorSis;
    E120PAR_DatGer = DatSis;
    E120PAR_UsuGer = CodUsu;
    E120PAR_CodCrp = "C";
    E120PAR_CodFcr = "01";
    @Quando for Saldo em Conta - Validar se possui valor compatível de saldo em conta@
    se (E120PAR_CodFpg = 11){      
      nCodCli = E120PED_CodCli;
      nCodEmp = E120PED_CodEmp;
      nCodFil = E120PED_CodFil;
      nNumPed = E120PED_NumPed;
      SQL_Criar(aCurPri);
      SQL_UsarAbrangencia(aCurPri,0);
      SQL_UsarSQLSenior2(aCurPri,0);
      SQL_DefinirComando(aCurPri,"SELECT Sum(VlrAbe) as VlrAbe FROM E301TCR \
                                  WHERE CODEMP=:nCodEmp \
                                    AND codtpt='DEV'    \
                                    AND SITTIT='AB'     \
                                    AND VLRABE > 0      \
                                    AND CODTNS<>'90330' \
                                    AND CODCLI=:nCodCli ");
      SQL_DefinirInteiro(aCurPri,"nCodEmp",nCodEmp);
      SQL_DefinirInteiro(aCurPri,"nCodCli",nCodCli);
      SQL_AbrirCursor   (aCurPri);
      nVlrDis= 0;
      se(SQL_EOF(aCurPri)=0){
        SQL_RetornarFlutuante(aCurPri,"VlrAbe",nVlrDis);
      }
      SQL_FecharCursor(aCurPri);
      SQL_Destruir(aCurPri);
      @Buscar Pedidos que já estão com Parcelas de saldo em conta deste mesmo cliente @
      SQL_Criar(aCurPri);
      SQL_UsarAbrangencia(aCurPri,0);
      SQL_UsarSQLSenior2(aCurPri,0);
      SQL_DefinirComando(aCurPri,"SELECT SUM(VLRPAR) AS VLRPAR FROM E120PAR \
                                  INNER JOIN E120PED                     \
                                     ON E120PED.CODEMP = E120PAR.CODEMP  \
                                    AND E120PED.CODFIL = E120PAR.CODFIL  \
                                    AND E120PED.NUMPED = E120PAR.NUMPED  \
                                  WHERE E120PAR.CODEMP = :nCodEmp \
                                    AND E120PED.CODCLI = :nCodCli \ 
                                    AND ((E120PED.CODFIL<>:nCodFil AND E120PED.NUMPED <> :nNumPed) OR  \
                                         (E120PED.NUMPED=:nNumPed AND E120PED.CODFIL <> :nCodFil) OR   \
                                         (E120PED.NUMPED<>:nNumPed AND E120PED.CODFIL = :nCodFil))     \
                                    AND E120PED.SITPED = 1 \
                                    AND E120PAR.CODFPG = 11 ");
      SQL_DefinirInteiro(aCurPri,"nCodEmp",nCodEmp);
      SQL_DefinirInteiro(aCurPri,"nCodCli",nCodCli); 
      SQL_DefinirInteiro(aCurPri,"nCodFil",nCodFil);
      SQL_DefinirInteiro(aCurPri,"nNumPed",nNumPed);
      SQL_AbrirCursor   (aCurPri);
      nVlrpar = 0;
      se(SQL_EOF(aCurPri)=0){
        SQL_RetornarFlutuante(aCurPri,"VLRPAR",nVlrPar);
      }
      SQL_FecharCursor(aCurPri);
      SQL_Destruir(aCurPri);
      nParAtu = E120PAR_VlrPar;
      nSldDis = nVlrDis - nVlrPar - nParAtu;
      ArredondarValor(nSldDis,2);
      se (nSldDis < 0 ){
        ConverteMascara(1, nVlrDis, aVlrDis, "Z.ZZZ.ZZZ.ZZ9,99");  LimpaEspacos(aSldDis);
        ConverteMascara(1, nVlrPar, aVlrPar, "Z.ZZZ.ZZZ.ZZ9,99");  LimpaEspacos(aVlrPar); 
        ConverteMascara(1, nParAtu, aVlrAtu, "Z.ZZZ.ZZZ.ZZ9,99");  LimpaEspacos(aVlrAtu);   
        ConverteMascara(1, nSldDis, aSldDis, "Z.ZZZ.ZZZ.ZZ9,99");  LimpaEspacos(aSldDis);
        CaracterParaAlfa(10,aEnter);
        aMsgRet = "O valor da parcela com saldo devedor, é maior que e o crédito disponível do cliente."+aEnter+
                  "Detalhes: " + aEnter +
                  " -> Crédito Disponível: " + aVlrDis + aEnter +
                  " -> Valor em parcelas:  " + aVlrPar + aEnter +
                  " -> Parcela atual:      " + aVlrAtu + aEnter +
                  " -> Saldo Devedor:      " + aSldDis;
        Mensagem(erro,aMsgRet);
      }
    }
  }
  se ((CodOpe="DepoisInserir") ou (CodOpe="DepoisAlterar")){
    nAltExc=1;  
  }
  se (CodOpe="DepoisExcluir"){
    nAltExc=1;
  }
  

Funcao CalculaVencimento2();
{
  Definir Data dVctPar;
  Definir Numero nDiaPar;
  Definir Cursor C_E120PAR_2;

  dVctPar = E120PAR_VCTPAR;
  nDiaPar = E120PAR_DIAPAR;
  nSeqPar = E120PAR_SEQPAR;
  Se((nDiaPar > 0) E (nSeqPar = 1))
  {
    E120PAR_VCTPAR = E120PED_DATEMI + nDIaPar;
    E120PAR_DIAPAR = 0;
  }
  Se((nDiaPar > 0) E (nSeqPar > 1))
  {
    C_E120PAR_2.SQL"SELECT SEQPAR, DIAPAR, VCTPAR FROM E120PAR WHERE CODEMP =:nCodEmp AND \
      CODFIL =:nCodFil AND NUMPED =:nNumPed AND SEQPAR = (:nSeqPar - 1)";
    C_E120PAR_2.AbrirCursor();
    Se(C_E120PAR_2.Achou)
    {  
      E120PAR_VCTPAR = C_E120PAR_2.VCTPAR + nDIaPar;
      E120PAR_DIAPAR = 0;
    }
    C_E120PAR_2.FecharCursor(); 
  }
  Se(dVctPar > 0)
  {
      E120PAR_DIAPAR = 0;
  }  
}
  