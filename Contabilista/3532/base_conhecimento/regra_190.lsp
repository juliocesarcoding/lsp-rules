/*******************************************************************************
  Criado por: Senior Curitiba\Alexandre Cruz                    Data: 24/06/2025
  Solicitante: Contabilista
  IR: VEN-120CNFEC01                                            Regra: 190
  
  Objetivo: Reimplementação da regra vinculada ao IR para bloqueio do pedido
  
  Finalidade: Permitir ou não o fechamento de um pedido. Executado antes do 
  fechamento, porém depois das consistência do fechamento, disponibilizando todas 
  os campos da tabela E120PED para consistência do usuário via regra. É 
  disponibilizada uma variável para retornar se o processo (fechamento) deve ou 
  não continuar. A regra não devolve nenhum valor através das variáveis para o 
  pedido (exceto o indicativo de bloqueio). No momento de execução da regra, os 
  valores dos campos do pedido ainda não foram modificados pelo processo de fechamento.
*******************************************************************************/
Definir Alfa   VSESTADO;                                      @ Informa do estado do pedido (assumirá sempre o valor "FECHANDO") @
Definir Alfa   VSORIGEM;                                      @ Origem será sempre PED (Pedido) @
Definir Alfa   VSTelaOrigem;                                  @ Representar uma tela em específico ou o processo do sistema responsável pela execução da rotina de pedido @
Definir Alfa   VSCodRoe;                                      @ Código da rota de entrega @
Definir Alfa   VSTnsPro;                                      @ Transação de pedidos para produto @
Definir Alfa   VSCodCpg;                                      @ Condição de pagamento @
Definir Numero VSBLOITE;                                      @ Indica (se diferente de zero) que deverá bloquear o processo de fechamento do pedido @
Definir Numero VSNumero;                                      @ Indica o número do pedido @
Definir Numero VSCodEmp;                                      @ Empresa @
Definir Numero VSCodFil;                                      @ Filial @
Definir Numero VSCodCli;                                      @ Cliente @
Definir Numero VSCodTra;                                      @ Transportadora @
Definir Numero VSVlrLiq;                                      @ Valor Líquido @

Definir Cursor cE062ROE;
Definir Alfa   aE120PED;
Definir Alfa   aE120IPD;
Definir Alfa   aE085CLI;
Definir Alfa   aE301TCR;
Definir Alfa   aLIMITE;
Definir Alfa   aSqlPed;
Definir Alfa   aSqlIpd;
Definir Alfa   aSqlCli;
Definir Alfa   aSqlTcr;
Definir Alfa   aSqlLim;
Definir Alfa   aMsgLog;
Definir Alfa   aTipFat;
Definir Alfa   aCodTpr;
Definir Alfa   aBlqPed;
Definir Alfa   aDesFpg;
Definir Alfa   aObsCom;
Definir Alfa   aPedOri;
Definir Alfa   aCodRam;
Definir Alfa   aNomCli;
Definir Alfa   aCodCrp;
Definir Alfa   aCliCon;
Definir Alfa   aTipBlo;
Definir Alfa   aCepEnt;
Definir Alfa   aCodTra;
Definir Alfa   aTitAbe;
Definir Alfa   aPedAbe;
Definir Alfa   aLimCre;
Definir Alfa   aVlrLiq;
Definir Alfa   aTipBloCre;
Definir Alfa   aObsFin;
Definir Data   dDatHoj;
Definir Data   dDatCad;
Definir Data   dUltPed;
Definir Alfa aCurE120IPD;
Definir NUmero nMccMin;
Definir Numero nMccMax;
Definir ALfa aCodPro;
Definir Numero nPerMarPed;

Definir interno.com.senior.cwb.neg.comerciais.monitoraPedido wsMonitoraPedido;
Definir interno.com.senior.cwb.precificacao.calculaMargem wsCalcularMarPedido;

Definir Funcao F_BLOQUEIO_ATRASO(Numero pnCliGre, Numero pnDiaAtr, Numero End pnCodRet);
Definir Funcao F_BLOQUEIO_LIMITE_CRED(Numero pnCliGre, Numero End pnCodRet);

aTipFat = "";                                                 @ Tipo Faturamento @
aCodTpr = "";                                                 @ Código da tabela de preço @
aBlqPed = "N";                                                @ Boquear Ped. Confirmar Pagto @
aDesFpg = "";                                                 @ Desc. da forma de pagto @
aObsCom = "";                                                 @ Observação comercial @
aPedOri = "";                                                 @ Preenchido quando criar um pedido automático na FL 01 para transferência @
aCodRam = "";                                                 @  Ramo da atividade @
aNomCli = "";                                                 @  Nome do cliente @
aCodCrp = "";                                                 @ Grupo do contas a receber @
aTipBlo = "";                                                 @ Tipo de bloqueio: Cliente ou Grupo (para inadimplência) @
aTipBloCre = "";                                              @ Tipo de bloqueio: Cliente ou Grupo (para crédito) @
aCepEnt = "";                                                 @ CEP de Entrega @
aTitAbe = "";                                                 @ Títulos em abertos @
aPedAbe = "";                                                 @ Pedidos em abertos @
aLimCre = "";                                                 @ Limite de crédito @
aVlrLiq = "";                                                 @ Valor líquido do pedido atual @
aObsFin = "";                                                 @ Observação Financeira @
dDatHoj = DatSis;                                             @ Data Atual @
dDatCad = 0;                                                  @ Data do cadastro do cliente @
dUltPed = 0;                                                  @ Data do último pedido @
nCodGre = 0;                                                  @ Código do grupo de empresas @
nMarAbs = 0;                                                  @ Margem Absoluta @
nPedOri = 0;                                                  @ Preenchido quando criar um pedido automático na FL 01 para transferência @
nCliCon = 0;                                                  @ Cliente Contrato @
nTipFpg = 0;                                                  @ Tipo de Pagamento @
nCodMot = 0;                                                  @ Código do motivo @
nMarMin = 0;                                                  @ Margem mínima p/ lançar pedidos @
nCepEnt = 0;                                                  @ CEP de Entrega @

IntParaAlfa(VSCodTra, aCodTra);

SE ((VSESTADO="FECHANDO") e (VSORIGEM="PED")){
    @ -------------------------------------------- Atualizar a margem do Pedido@
    wsCalcularMarPedido.CodEmp = VSCodEmp;
    wsCalcularMarPedido.CodFil = VSCodFil;
    wsCalcularMarPedido.NumPed = VSNumero;
    wsCalcularMarPedido.SeqIpd = 0; 
    
    wsCalcularMarPedido.Executar();
    
    aMsgLog = wsCalcularMarPedido.ErroExecucao;
    LimpaEspacos(aMsgLog);
    SE (aMsgLog <> ""){
        GeraLog(aMsgLog);
    } SENAO {
        nStatus = wsCalcularMarPedido.statusRetorno;
        SE (nStatus <> 1){
            aMsgLog = wsCalcularMarPedido.mensagemRetorno;
            GeraLog(aMsgLog);
        }
    }
    
    @ ----------- Buscar os campos personalizados dos dados gerais dos pedidos @
    aSqlPed = "SELECT E120PED.USU_TipFat, E120PED.USU_CliCon, E120PED.USU_PedOri, E120PED.USU_MarAbs, \
                      E066FPG.DesFpg, E066FPG.TipFpg, E066FPG.USU_PedBlq, E090REP.USU_MarMin, \
                      (CASE WHEN E073RED.CODTRA > 0 THEN E073RED.CEPTRA \
                            WHEN E120PED.SEQENT > 0 THEN E085ENT.CEPENT \
                            WHEN E085CLI.CEPENT > 0 THEN E085CLI.CEPENT \
                            ELSE E085CLI.CEPCLI  \         
                       END) CepEnt \ 
                 FROM E120PED \
           INNER JOIN E085CLI \
                   ON E085CLI.CODCLI = E120PED.CODCLI \      
           INNER JOIN E085HCL \
                   ON E085HCL.CODEMP = E120PED.CODEMP \
                  AND E085HCL.CODFIL = E120PED.CODFIL \
                  AND E085HCL.CODCLI = E120PED.CODCLI \
            LEFT JOIN E066FPG \
                   ON E120PED.CodEmp = E066FPG.CodEmp \
                  AND E120PED.CODFPG = E066FPG.CODFPG  \
            LEFT JOIN E090REP \
                   ON E120PED.CodRep = E090REP.CodRep \
                  AND E120PED.CodFpg = E066FPG.CodFpg \
            LEFT JOIN E085ENT \
                   ON E120PED.CODCLI = E085ENT.CODCLI \
                  AND E120PED.SEQENT = E085ENT.SEQENT \
            LEFT JOIN E073TRA \
                   ON E085HCL.CODTRA = E073TRA.CODTRA \
            LEFT JOIN E073TRA E073RED \
                   ON E085HCL.CODRED = E073RED.CODTRA \       
                WHERE E120PED.CodEmp = :VSCodEmp \
                  AND E120PED.CodFil = :VSCodFil \
                  AND E120PED.NumPed = :VSNumero ";

    SQL_Criar(aE120PED);
    
    SQL_UsarAbrangencia(aE120PED, 0);
    SQL_UsarSQLSenior2 (aE120PED, 0);
    
    SQL_DefinirComando (aE120PED, aSqlPed);
    SQL_DefinirInteiro (aE120PED, "VSCodEmp", VSCodEmp);
    SQL_DefinirInteiro (aE120PED, "VSCodFil", VSCodFil);
    SQL_DefinirInteiro (aE120PED, "VSNumero", VSNumero);
    
    SQL_AbrirCursor(aE120PED);
      SE (SQL_EOF(aE120PED) = 0){
          SQL_RetornarAlfa     (aE120PED, "USU_TipFat", aTipFat);               LimpaEspacos(aTipFat);
          SQL_RetornarAlfa     (aE120PED,     "DesFpg", aDesFpg);
          SQL_RetornarAlfa     (aE120PED, "USU_PEDBLQ", aBlqPed);               LimpaEspacos(aBlqPed);
          SQL_RetornarInteiro  (aE120PED, "USU_PedOri", nPedOri);
          SQL_RetornarInteiro  (aE120PED,     "TipFpg", nTipFpg);
          SQL_RetornarFlutuante(aE120PED, "USU_MarMin", nMarMin);
          SQL_RetornarFlutuante(aE120PED, "USU_MarAbs", nMarAbs);
          SQL_RetornarInteiro  (aE120PED,     "CepEnt", nCepEnt);               IntParaAlfa(nCepEnt, aCepEnt);
          
          @ acrescentado "e (aTipFat<>"T")" por Guilherme Born chamado 322812 - Magnus @
          SE ((aTipFat <> "N") E (aTipFat <> "T")){
              SQL_RetornarInteiro(aE120PED, "USU_CliCon", nCliCon);
          }
      }
    SQL_FecharCursor(aE120PED);
    SQL_Destruir(aE120PED);
    
    /***************************************************************************
      Bloquear o fechamento do pedido quando não informado o tipo para as transações
      abaixo
    ***************************************************************************/
    SE ((VSTnsPro <> "90100") e (VSTnsPro <> "90110") e (VSTnsPro <> "9010D") e (VSTnsPro <> "9010F") e (VSTnsPro <> "9011E") e
        (VSTnsPro <> "9010G") e (VSTnsPro <> "9011G") e (VSTnsPro <> "90113") e (VSTnsPro <> "90126") e (VSTnsPro <> "90127") e
        (VSTnsPro <> "90152") e (VSTnsPro <> "90153") e (VSTnsPro <> "90190") e (VSTnsPro <> "90113") e (VSTnsPro <> "9010S") e
        (VSTnsPro <> "9011F") e (VSTnsPro <> "90125") e (VSTnsPro <> "90156") e (VSTnsPro <> "90157") e (aTipFat = "")){
        GeraLog("Não foi informado o tipo de faturamento do pedido!!");
    }
    
    /***************************************************************************
      Validação para as transações que Obriga informar tabela de preço
      09/04/2024 - Alexandre e Denizia - incluído transações 90156 e 90157 
    ***************************************************************************/
    aSqlIpd = "SELECT CodTpr \
                 FROM E120IPD \
                WHERE CODEMP = :VSCodEmp \
                  AND CODFIL = :VSCodFil \
                  AND NUMPED = :VSNumero \
                  AND CodTpr = ' '     \
                  AND TnsPro IN ('90110', '90120', '90100', '90130', '9011A', '90999', '9011C', '9011E', '90155', \
                                 '90115', '90113', '9010T', '90117', '90125', '90190', '901AC', '9015C', '90113', \
                                 '9010S', '90125', '90156', '90157')";
    
    SQL_Criar(aE120IPD);
    
    SQL_UsarAbrangencia(aE120IPD, 0);
    SQL_UsarSQLSenior2 (aE120IPD, 0);
    
    SQL_DefinirComando (aE120IPD, aSqlIpd);
    SQL_DefinirInteiro (aE120IPD, "VSCodEmp", VSCodEmp);
    SQL_DefinirInteiro (aE120IPD, "VSCodFil", VSCodFil);
    SQL_DefinirInteiro (aE120IPD, "VSNumero", VSNumero);
    
    SQL_AbrirCursor(aE120IPD);
      SE (SQL_EOF(aE120IPD) = 0){
          SQL_FecharCursor(aE120IPD);
          SQL_Destruir(aE120IPD);
          
          GeraLog("Não pode ser inserido pedido sem tabela de preço!!");
      }
    SQL_FecharCursor(aE120IPD);
    SQL_Destruir(aE120IPD);
    
    @ - Monitorar Pedido para Agrupamento, Transferência entre Filiais, etc... @
    wsMonitoraPedido.CodEmp = VSCodEmp;
    wsMonitoraPedido.CodFil = VSCodFil;
    wsMonitoraPedido.NumPed = VSNumero;
    wsMonitoraPedido.Executar();
    aMsgLog = wsMonitoraPedido.ErroExecucao;
    LimpaEspacos(aMsgLog);
    SE (aMsgLog <> ""){
        GeraLog(aMsgLog);
    } SENAO {
        SE (wsMonitoraPedido.statusProcesso <> 1){
            aMsgLog = wsMonitoraPedido.mensagemProcesso;
            GeraLog(aMsgLog);
        }
    }
    
    @ ------------------------------- Realizar bloqueios por transação e tipos @
    SE ((VSTnsPro = "90130") ou (aTipFat = "AT")){
        aObsCom = "*** BLOQUEADO AGUARDANDO APROVAÇÃO DO CLIENTE 90130 ou AT! ***"; 
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 212, "CPR", "S", "G");
        
    }
    
    SE (VSTnsPro = "90117"){    
        aObsCom = "*** BLOQUEADO AGUARDANDO APROVAÇÃO DO CLIENTE 90117! ***"; 
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 212, "CPR", "S", "G");
      
        IntparaAlfa(nPedOri, aPedOri); 
        aObsCom = "*** BLOQUEADO AGUARDANDO PAGAMENTO TIPO AF ("+aPedOri+")! ***"; 
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 214, "FIN", "S", "G");
    }
    
    @ Colocar Transações que não precisa validar regras de bloqueios de pedidos @
    SE ((VSTnsPro <> "90117") E (VSTnsPro <> "90113") E (VSTnsPro <> "90152") E (VSTnsPro <> "9012T") E (VSTnsPro <> "90114") E (VSTnsPro <> "90190") E
        (VSTnsPro <> "9011D") E (VSTnsPro <> "9010F") E (VSTnsPro <> "9011E") E (VSTnsPro <> "9011F") E (VSTnsPro <> "9010H") E (VSTnsPro <> "90128") E
        (VSTnsPro <> "")      E (VSTnsPro <> " ")     E (aObsCom = "")){
        aObsCom = "*** BLOQUEADO AGUARDANDO APROVAÇÃO DO CLIENTE! ***";
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 212, "CPR", "S", "G");
    }
    
    @ ---------------------- Bloqueio pedidos de bonificação, doação ou brinde @
    SE ((VSTnsPro = "BRINDE") OU (VSTnsPro = "90114") OU (VSTnsPro = "90113")){
        aObsCom = "*** PEDIDOS DE BONIFICAÇÃO, DOAÇÃO OU BRINDE! ***"; 
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 208, "VEN", "S", "G");
        VAPARA PULAR_BLOQUEIO_FINANCEIRO;
    }
    
    @ --------------- Bloqueios e consistëncias referente aos dados do cliente @
    @ Valida se o cliente é de contrato @
    SE (nCliCon > 0){
        nCodCli = nCliCon;
    } SENAO {
        nCodCli = VSCodCli;
    }
    
    /***************************************************************************
      Criado por: Senior Curitiba\Alexandre Cruz              Data: 16/05/2025
      
      Solicitante: Contabilista\Guilherme Born e Marlene (Financeiro)

      Chamado: 331617 - ATUALIZAR REGRA DE BLOQUEIO FINANCEIRO E MENSAGEM
      Chamado: 331619 - INCLUSÃO DO CLIENTE "M - MARKETPLACE" NA REGRA DO FINANCEIRO
    ***************************************************************************/
    aSqlCli = "SELECT E085CLI.CODMOT, E085CLI.CODRAM, E085CLI.DATCAD, E085CLI.USU_UltPed, \
                      E085CLI.NOMCLI, E085CLI.CODGRE, E085HCL.CodCrp \
                 FROM E085CLI \
           INNER JOIN E085HCL \
                   ON E085HCL.CodCli = E085CLI.CodCli \
                WHERE E085CLI.CODCLI =  :nCodCli \
                  AND E085HCL.CodEmp = :VSCodEmp \
                  AND E085HCL.CodFil = :VSCodFil ";
    
    SQL_Criar(aE085CLI);
    
    SQL_UsarAbrangencia(aE085CLI, 0);
    SQL_UsarSQLSenior2 (aE085CLI, 0);
    
    SQL_DefinirComando (aE085CLI, aSqlCli);
    SQL_DefinirInteiro (aE085CLI,  "nCodCli", nCodCli);
    SQL_DefinirInteiro (aE085CLI, "VSCodEmp", VSCodEmp);
    SQL_DefinirInteiro (aE085CLI, "VSCodFil", VSCodFil);
    
    SQL_AbrirCursor(aE085CLI);
      SE (SQL_EOF(aE085CLI) = 0){
          SQL_RetornarAlfa   (aE085CLI, "CodRam", aCodRam);
          SQL_RetornarAlfa   (aE085CLI, "NomCli", aNomCli);                     LimpaEspacos(aNomCli);
          SQL_RetornarAlfa   (aE085CLI, "CodCrp", aCodCrp);                     LimpaEspacos(aCodCrp);
          SQL_RetornarData   (aE085CLI, "DatCad", dDatCad);
          SQL_RetornarData   (aE085CLI, "USU_UltPed", dUltPed);
          SQL_RetornarInteiro(aE085CLI, "CodMot", nCodMot);
          SQL_RetornarInteiro(aE085CLI, "CodGre", nCodGre);
          
          SE (nCliCon > 0){
              IntParaAlfa (nCliCon, aCliCon);
              aNomCli = "CLIENTE CONTRATO: " + aCliCon + " - " + aNomCli;
          } SENAO {
              aNomCli = "";
          }
          
          /********************************************************************* 
            Alterado por: Senior Curitiba\Alexandre Cruz 
            Solicitado por: Contabilista\Marlene - Data: 26/11/2025
            Não ter bloqueio financeiro quando o tipo da forma de pagamento for:
             -> 1 - Dinheiro
             -> 6 - Cartão Crédito
             -> 7 - Cartão Débito
             -> 8 - Cartão Manual
             
             Com exceção se a forma de pagto ter o indicativo de bloqueio de pedido
          *********************************************************************/
          SE ((aBlqPed <> "S") E
              ((nTipFpg = 1) OU (nTipFpg = 6) OU (nTipFpg = 7) OU (nTipFpg = 8))
             ){
              VAPARA FINAL_BLOQUEIOS_ATRASOS;
          }
          
          @ Validar condição de pagto do pedido - 015 - Pagamento Antecipado - Bloquear para validar o pagamento @
          SE ((VSCodCpg = "015") ou (aBlqPed = "S")){
              aObsCom = aNomCli+" *** CONFERIR PAGAMENTO "+aDesFpg+"! ***"; 
              GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 207, "FIN", "S", "G");
              VAPARA FINAL_BLOQUEIOS_ATRASOS;
          }
          
          /*********************************************************************
            Bloqueios por motivos etipo de pgamento da forma de pagto
            A vista ou Alguma Forma de Cartão e Forma de Pagamento Boleto Web (6)
          *********************************************************************/
          SE ((VSCODFPG <> 6) E 
              (nTipFpg <> 1)  E (nTipFpg <> 6) E (nTipFpg <> 7) E (nTipFpg <> 8) E (nTipFpg <> 30) E (nTipFpg <> 31) E 
              (VSTnsPro <> "90122")){
              @ Clientes bloqueados por Inerte - Sem compra nos últimos 180 dias @
              SE (nCodMot = 300){
                  aObsCom = aNomCli+"*** CLIENTE INERTE MOTIVO - 300! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ CLIENTE BLOQUEADO - B @
              SE (nCodMot = 302){
                  aObsCom = aNomCli + " *** AÇÃO ADMINISTRATIVA - 302! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ AÇÃO ADMINISTRATIVA @
              SE (nCodMot = 303){
                  aObsCom = aNomCli+"*** AÇÃO ADMINISTRATIVA - 303! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ BLOQUEIO ATUALIZAÇÃO CADASTRAL @
              SE (nCodMot = 304){
                  aObsCom = aNomCli+"*** ATUALIZAÇÃO CADASTRAL - 304! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ BLOQUEIO JURÍDICO @
              SE (nCodMot = 305){
                  aObsCom = aNomCli+"*** BLOQUEIO JURÍDICO - 305! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ BLOQUEIO RENEGOCIAÇÃO @
              SE (nCodMot = 306){
                  aObsCom = aNomCli+"*** BLOQUEIO RENEGOCIAÇÃO - 306! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 204, "FIN", "S", "G");
              }
              
              @ Verificar se Cadastro de cliente for novo - Cadastrado nos ultimos 7 dias @
              SE ((dDatHoj - dDatCad) <= 7){                              
                  aObsCom = aNomCli+"*** CLIENTE NOVO. REQUER ANÁLISE! ***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 205, "FIN", "S", "G");  
              }
              
              @ Buscar valor limite de compra para cliente contrato para tipo de faturamento O ou AT @
              SE ((aTipFat = "O") ou (aTipFat = "AT") @ou (aTipFat="T")@){       @comentado por Guilherme Born conforme chamado 322812 - Magnus@
                  aSqlLim = "SELECT getLimitCompra(:nCodCli) AS VlrLim FROM DUAL";
                  
                  SQL_Criar(aLIMITE);
                  SQL_UsarAbrangencia(aLIMITE, 0);
                  SQL_UsarSQLSenior2 (aLIMITE, 0);
                  SQL_DefinirComando (aLIMITE, aSqlLim); 
                  SQL_DefinirInteiro (aLIMITE,"nCodCli", nCodCli);
                  
                  SQL_AbrirCursor(aLIMITE);
                    SE (SQL_EOF(aLIMITE) = 0) {
                        SQL_RetornarFlutuante(aLIMITE, "VlrLim", nVlrLimit);
                        nVlrLimit = nVlrLimit - nVlrLiq;
                        
                        SE (nVlrLimit <= 0){
                           aObsCom = "*** Limite de crédito do cliente/contrato ("+aNomCli+")! ***"; 
                           GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 206, "FIN", "S", "G");                            
                        }
                    }
                  SQL_FecharCursor(aLIMITE);
                  SQL_Destruir(aLIMITE); 
              }
              
          }
          
          /***************** Bloqueios por atrasos de títulos *****************/
          /*********************************************************************
            Se no cadastro do CLIENTE, no campo "GRUPO CONTAS RECEBER" estiver com a informação M - MARKETPLACE:
            Deve bloquear a partir de 5 dias de atraso e apresentar a mensagem : 5 dias
            de atraso na avaliação de aprovaçoes do financeiro 
          *********************************************************************/
          SE (aCodCrp = "M"){
              @ Verifica se possui algum título com vencimento maior ou igual à 5 dias @
              aSqlTcr = " SELECT E301TCR.CODEMP, E301TCR.CODFIL, E301TCR.NUMTIT, E301TCR.CODTPT, E301TCR.VCTPRO, \ 
                                 TRUNC(SYSDATE - E301TCR.VCTPRO) AS DiasAtraso \
                            FROM E301TCR \
                           WHERE E301TCR.SITTIT IN ('AB', 'AS') \
                             AND E301TCR.CODCLI = :nCodCli \
                             AND TRUNC(SYSDATE - E301TCR.VCTPRO) >= 5";
                                 /* E301TCR.CODEMP = :VSCodEmp \
                             AND E301TCR.CODFIL = :VSCODFIL \
                             AND  */
              SQL_Criar(aE301TCR);
              
              SQL_UsarAbrangencia(aE301TCR, 0);
              SQL_UsarSQLSenior2 (aE301TCR, 0);
              
              SQL_DefinirComando (aE301TCR, aSqlTcr);
              @SQL_DefinirInteiro (aE301TCR, "VSCodEmp", VSCodEmp);@
              @SQL_DefinirInteiro (aE301TCR, "VSCODFIL", VSCODFIL);@
              SQL_DefinirInteiro (aE301TCR,  "nCodCli",  nCodCli);
              
              SQL_AbrirCursor(aE301TCR);
                SE (SQL_EOF(aE301TCR) = 0){
                    SQL_FecharCursor(aE301TCR);
                    SQL_Destruir(aE301TCR);
                    aObsFin = aNomCli + " ***TÍTULOS VENCIDOS A MAIS DE 5 DIAS DO CLIENTE***";
                    GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsFin, 206, "FIN", "S", "G");
                    
                    VAPARA FINAL_BLOQUEIOS_ATRASOS;
                } 
              SQL_FecharCursor(aE301TCR);
              SQL_Destruir(aE301TCR);
          }
          
          /*********************************************************************
           Bloqueio de títulos em atraso
           Análise por cliente quando:
             a) No campo "GRUPO CONTAS RECEBER" estiver com a informação D-CONTRATO
             b) Ramo da atividade igual: D (15/08/2025 - por Alexandre Cruz ==> Marlene pediu para 
                         trocar tocas as tratavias do ramo da ativide pelo "Grupo Contas Receber"
             c) Código do grupo econômico igual à 0 
          *********************************************************************/
          nCodErr = 0;
          aObsCom = "";
          
          SE ((aCodCrp = "D") OU (aCodCrp = "M") OU (nCodGre = 0)) {  @ OU (aCodRam = "D") 15/08/2025 @
              aTipBlo = "CLIENTE";
              nCliGre = nCodCli;
                                
          } SENAO {
              aTipBlo = "GRUPO";
              nCliGre = nCodGre;
          }
          
          @ O bloqueio de crédito não considera o grupo do contas a receber - considera sempre se tem grupo econômico vinculado (18/08/2025) @
          SE ((aCodCrp <> "D") E (aCodCrp <> "M") E (nCodGre <> 0)){
              aTipBloCre = "GRUPO";
              nCliGreCre = nCodGre;
          } SENAO {
              aTipBloCre = "CLIENTE";
              nCliGreCre = nCodCli;
          }
          
          /*
          @ Validar condição de pagto do pedido - 015 - Pagamento Antecipado - Bloquear para validar o pagamento @
          SE ((VSCodCpg = "015") ou (aBlqPed = "S")){
              aObsCom = aNomCli+" *** CONFERIR PAGAMENTO "+aDesFpg+"! ***"; 
              GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 207, "FIN", "S", "G");
              VAPARA FINAL_BLOQUEIOS_ATRASOS;
          }  */
          
          @ --------------------------------- 15/08/2025 - Bloqueio de Crédito @
          F_BLOQUEIO_LIMITE_CRED(nCliGreCre, nCodErr);
          
          SE (nCodErr > 0){
              GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 206, "FIN", "S", "G");
          }
          
          @ Clientes REVENDA - Bloqueia quanto títulos vencidos a mais de 1 dias @
          SE (aCodCrp = "R"){  @ aCodRam = "R" 15/08/2025 @
              F_BLOQUEIO_ATRASO(nCliGre, 1, nCodErr);
              
              SE (nCodErr > 0){
                  aObsCom = aNomCli+"*** TÍTULOS VENCIDOS A MAIS DE 1 DIA DO " + aTipBlo + "!***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 206, "FIN", "S", "G");
                  VAPARA FINAL_BLOQUEIOS_ATRASOS;
              } 
          }
          
          @ Clientes Não contrato - bloqueia quando título vencidos a mais de 1 dia @
          SE ((nCliCon = 0) E ((aCodCrp <> "R") E (aCodCrp <> "D") )){   @ ((aCodRam <> "R") E (aCodRam <> "D")) 15/08/2025 @
              F_BLOQUEIO_ATRASO(nCliGre, 1, nCodErr);
              
              SE (nCodErr > 0){
                  aObsCom = aNomCli+"*** TÍTULOS VENCIDOS A MAIS DE 1 DIA DO " + aTipBlo + "!***"; 
                  GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 206, "FIN", "S", "G");
                  VAPARA FINAL_BLOQUEIOS_ATRASOS;
              } 
          }
          
          
          @ Bloqueio título vencidos a mais de 29 dias @
          F_BLOQUEIO_ATRASO(nCliGre, 29, nCodErr);
          
          SE (nCodErr > 0){
              aObsCom = aNomCli + " *** TÍTULOS VENCIDOS A MAIS DE 30 DIAS DO " + aTipBlo + "!***";
              GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 206, "FIN", "S", "G");
              VAPARA FINAL_BLOQUEIOS_ATRASOS;
          }
          
          FINAL_BLOQUEIOS_ATRASOS:
      }
    SQL_FecharCursor(aE085CLI);
    SQL_Destruir(aE085CLI);
    
    PULAR_BLOQUEIO_FINANCEIRO:
    
    @ Margem Ponderada do Pedido não pode ser Menor que a Margem Mínima do Representante @
    Se(nMarMin > 0)
    {
        /*O trecho da regra a seguir iniciou-se o desenvolvimento no dia 24/10/2025 
      por Julio Cesar - Destemidos. O objetivo deste trecho é bloquear o pedido
      caso um ou mais itens esteja abaixo do minimo OU acima do maximo de markup
      cadastro na tabela USU_T075ESC de acordo com o markup do representante*/
        SQL_Criar(aCurE120IPD);
        SQL_UsarAbrangencia(aCurE120IPD, 0);
        SQL_UsarSQLSenior2(aCurE120IPD, 0);
        SQL_DefinirComando(aCurE120IPD, "SELECT E075PRO.USU_MCCMin, E120IPD.CODPRO, E120IPD.USU_PERMAR, \
                                         E075PRO.USU_MCCMax         \
                                            FROM e120ipd                \
                                            LEFT JOIN E075PRO       \
                                            ON E075PRO.CODEMP = E120IPD.CODEMP  \
                                            AND E075PRO.CODPRO = E120IPD.CODPRO  \
                                            WHERE e120ipd.CODEMP=:VSCODEMP \
                                            AND e120ipd.CODFIL=:VSCODFIL \
                                            AND e120ipd.NUMPED=:VSNUMERO  \
                                            AND E075PRO.USU_MCCMIN > 0");
        SQL_DefinirInteiro(aCurE120IPD,"VSCODEMP", VSCODEMP);
        SQL_DefinirInteiro(aCurE120IPD,"VSCODFIL", VSCODFIL);
        SQL_DefinirInteiro(aCurE120IPD,"VSNUMERO", VSNUMERO);
        SQL_AbrirCursor(aCurE120IPD);
        Enquanto (SQL_EOF(aCurE120IPD) = 0) {
          SQL_RetornarFlutuante(aCurE120IPD,"USU_MCCMIN", nMccMin);
          SQL_RetornarFlutuante(aCurE120IPD,"USU_MCCMAX", nMccMax);
          SQL_RetornarFlutuante(aCurE120IPD,"USU_PERMAR", nPerMarPed);
          SQL_RetornarAlfa(aCurE120IPD,"CODPRO", aCodPro);

          Se((nPerMarPed <  nMccMin)){
            aObsCom = aNomCli+"*** MARGEM DO ITEM " + aCodPro +" É MENOR QUE MINIMA  CONFIGURADA NO CADASTRO DO ITEM  ***"; 
            GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 201, "VEN", "S", "G");
          }
          Sql_proximo (aCurE120IPD);
        }
        Sql_fecharcursor(aCurE120IPD);
        Sql_Destruir (aCurE120IPD);
    }
    
    
    SE (nMarAbs < nMarMin){
        aObsCom = aNomCli + " *** MARGEM ABSOLUTA PEDIDO MENOR QUE MARGEM MÍNIMA VENDEDOR! ***"; 
        GeraObsBloPed(VSCodEmp, VSCodFil, VSNumero, aObsCom, 203, "VEN", "S", "G");
    }
    
    
    nValidaRota=1;
    LimpaEspacos(VSCodRoe);
    
    @ Valida se o código da rota está informado no CEP de entrada ou na transportadora @
    SE ((nValidaRota = 1) E (VSCodTra > 0) E (VSCodRoe = "")){
        SE ((VSCodTra = 1) OU (VSCodTra = 274)){
            cE062ROE.SQL"SELECT USU_CODROE \
                           FROM E008CEP \
                          WHERE :nCepEnt BETWEEN CEPINI AND CEPFIM \
                            AND USU_CODROE <> ' ' \
                       ORDER BY USU_CODROE desc";

            aMsgLog = "O CEP de entrega " + aCepEnt + " não possui código da Rota informado!!";
        } SENAO {
            cE062ROE.SQL"SELECT USU_CODROE \
                           FROM E073TRA \
                          WHERE CODTRA = :VSCodTra \
                            AND USU_CODROE <> ' ' ";
            
            aMsgLog = "A Transportadora " + aCodTra + " não possui código da Rota informado!!";
        }
        
        cE062ROE.AbrirCursor();
        SE (cE062ROE.NaoAchou){
            cE062ROE.FecharCursor();
            VSBLOITE = 1;
            GeraLog(aMsgLog);
        }
      cE062ROE.FecharCursor();
        
    }    
}
@ -------------------------------------------------------------------- FUNÇÕES @
/*******************************************************************************
  Função para validar se o cliente ou grupo deve ser bloqueado por títulos em
  atraso
  pnCodRet - Opções: 0 - não bloquear; 1 - bloquear
  pnCliCre => código do cliente ou do grupo, conforme TipBlo
  pnDiaAtr => Qtde de dias em atraso
*******************************************************************************/
Funcao F_BLOQUEIO_ATRASO(Numero pnCliGre, Numero pnDiaAtr, Numero End pnCodRet);{
    nCodRet = 0;
    
    SE (aTipBlo = "CLIENTE"){
        aSqlTcr = " SELECT E301TCR.CODEMP, E301TCR.CODFIL, E301TCR.NUMTIT, E301TCR.CODTPT, E301TCR.VCTPRO, \ 
                           TRUNC(SYSDATE - E301TCR.VCTPRO) AS DiasAtraso \
                      FROM E301TCR \
                INNER JOIN E002TPT \
                        ON E002TPT.CODTPT = E301TCR.CODTPT \
                     WHERE E301TCR.CODEMP = :VSCodEmp \
                       AND E301TCR.SITTIT IN ('AB', 'AS') \
                       AND E002TPT.RECSOM <> 'C' \
                       AND E301TCR.CODCLI = :pnCliGre \
                       AND TRUNC(SYSDATE - E301TCR.VCTPRO) > :pnDiaAtr ";
    } SENAO {
        aSqlTcr = " SELECT E301TCR.CODEMP, E301TCR.CODFIL, E301TCR.NUMTIT, E301TCR.CODTPT, E301TCR.VCTPRO, \ 
                           TRUNC(SYSDATE - E301TCR.VCTPRO) AS DiasAtraso \
                      FROM E301TCR \
                INNER JOIN E085CLI \
                        ON E301TCR.CODCLI = E085CLI.CODCLI \
                INNER JOIN E002TPT \
                        ON E002TPT.CODTPT = E301TCR.CODTPT \ 
                     WHERE E301TCR.CODEMP = :VSCodEmp \
                       AND E301TCR.SITTIT IN ('AB', 'AS') \
                       AND E002TPT.RECSOM <> 'C' \
                       AND E085CLI.CODGRE = :pnCliGre \
                       AND TRUNC(SYSDATE - E301TCR.VCTPRO) > :pnDiaAtr ";
    }
    @ AND E301TCR.CODFIL = :VSCodFil \ @
    SQL_Criar(aE301TCR);
              
    SQL_UsarAbrangencia(aE301TCR, 0);
    SQL_UsarSQLSenior2 (aE301TCR, 0);
    
    SQL_DefinirComando (aE301TCR, aSqlTcr);
    SQL_DefinirInteiro (aE301TCR, "VSCodEmp", VSCodEmp);
    @SQL_DefinirInteiro (aE301TCR, "VSCodFil", VSCodFil);@
    SQL_DefinirInteiro (aE301TCR, "pnCliGre", pnCliGre);
    SQL_DefinirInteiro (aE301TCR, "pnDiaAtr", pnDiaAtr);
    
    SQL_AbrirCursor(aE301TCR);
      SE (SQL_EOF(aE301TCR) = 0){
          nCodRet = 1;
      } 
    SQL_FecharCursor(aE301TCR);
    SQL_Destruir(aE301TCR);
    
    pnCodRet = nCodRet;
}   

/*******************************************************************************
  Função para validar se o cliente ou grupo deve ser bloqueado por limite de crédito
  pnCodRet - Opções: 0 - não bloquear; 1 - bloquear
  pnCliCre => código do cliente ou do grupo, conforme TipBlo
*******************************************************************************/
Funcao F_BLOQUEIO_LIMITE_CRED(Numero pnCliGre, Numero End pnCodRet);{
    aTitAbe = "";                   @ Valor dos Títulos em abertos @
    aPedAbe = "";                   @ Valor dos Pedidos em abertos @
    aLimCre = "";                   @ Limite de crédito @
    aVlrLiq = "";                   @ Vlr. Líquido do pedido atual @
    nCodRet = 0;
    nTitAbe = 0;                    @ Valor dos Títulos em abertos @
    nPedAbe = 0;                    @ Valor dos Pedidos em abertos @
    nLimCre = 0;                    @ Limite de crédito @

    SE (aTipBloCre = "CLIENTE"){
        @ ------------------------------ Consulta o valor em aberto do títulos @
        aSqlTcr = " SELECT SUM(E301TCR.VLRABE) TitAbe \
                      FROM E301TCR \
                INNER JOIN E002TPT \ 
                        ON E002TPT.CODTPT = E301TCR.CODTPT \
                     WHERE E301TCR.CODCLI = :pnCliGre \
                       AND E301TCR.SITTIT NOT IN ('CA','LQ') \
                       AND E301TCR.VLRABE > 0 \
                       AND E002TPT.VenCac = 'S' \
                       AND E002TPT.RECSOM <> 'C' ";
        
        @ ---------------------------------------- Valor em aberto dos pedidos @
        aSqlPed = " SELECT SUM(E120IPD.VLRLIQ) PedAbe \
                      FROM E120PED \
                INNER JOIN E120IPD \
                        ON E120IPD.CODEMP = E120PED.CODEMP \ 
                       AND E120IPD.CODFIL = E120PED.CODFIL \
                       AND E120IPD.NUMPED = E120PED.NUMPED \
                INNER JOIN E085CLI \ 
                        ON E085CLI.CODCLI = E120PED.CODCLI \
                     WHERE E120PED.CODCLI = :pnCliGre \
                       AND E120PED.SITPED IN (1,2) \
                       AND E120IPD.SITIPD IN (1,2) \
                       AND E120IPD.NUMPED <> :VSNumero ";
                       
        @ ----------------------------------------- Valor do limite de crédito @
        aSqlLim = " SELECT MAX(VLRLIM) LIMCRE \
                      FROM E085HCL \
                     WHERE CODCLI = :pnCliGre ";
    } SENAO {
        @ ------------------------------ Consulta o valor em aberto do títulos @
        aSqlTcr = " SELECT SUM(E301TCR.VLRABE) TitAbe \
                      FROM E301TCR \
                INNER JOIN E002TPT \
                        ON E002TPT.CODTPT = E301TCR.CODTPT \
                INNER JOIN E085CLI \ 
                        ON E085CLI.CODCLI = E301TCR.CODCLI \        
                     WHERE E301TCR.SITTIT NOT IN ('CA','LQ') \
                       AND E301TCR.VLRABE > 0 \
                       AND E002TPT.VenCac = 'S' \
                       AND E002TPT.RECSOM <> 'C' \
                       AND E085CLI.CODGRE = :pnCliGre ";
        
        @ ---------------------------------------- Valor em aberto dos pedidos @
        aSqlPed = " SELECT SUM(E120IPD.VLRLIQ) PedAbe \
                      FROM E120PED \
                INNER JOIN E120IPD \
                        ON E120IPD.CODEMP = E120PED.CODEMP \ 
                       AND E120IPD.CODFIL = E120PED.CODFIL \
                       AND E120IPD.NUMPED = E120PED.NUMPED \
                INNER JOIN E085CLI \ 
                        ON E085CLI.CODCLI = E120PED.CODCLI \
                     WHERE E085CLI.CODGRE = :pnCliGre \
                       AND E120PED.SITPED IN (1,2) \
                       AND E120IPD.SITIPD IN (1,2) \
                       AND E120IPD.NUMPED <> :VSNumero ";
                       
        @ ----------------------------------------- Valor do limite de crédito @
        aSqlLim = " SELECT MAX(VLRLIM) LIMCRE \ 
                      FROM E069HGR \ 
                     WHERE CODGRE = :pnCliGre ";               
    }
    @ ---------------------------------------- Buscar valor aberto dos títulos @
    SQL_Criar(aE301TCR);
              
    SQL_UsarAbrangencia(aE301TCR, 0);
    SQL_UsarSQLSenior2 (aE301TCR, 0);
    
    SQL_DefinirComando (aE301TCR, aSqlTcr);
    SQL_DefinirInteiro (aE301TCR, "pnCliGre", pnCliGre);
    
    SQL_AbrirCursor(aE301TCR);
      SE (SQL_EOF(aE301TCR) = 0){
          SQL_RetornarFlutuante(aE301TCR, "TitAbe", nTitAbe);
      } 
    SQL_FecharCursor(aE301TCR);
    SQL_Destruir(aE301TCR);
    
    @ ---------------------------------------- Buscar valor aberto dos pedidos @
    SQL_Criar(aE120PED);
              
    SQL_UsarAbrangencia(aE120PED, 0);
    SQL_UsarSQLSenior2 (aE120PED, 0);
    
    SQL_DefinirComando (aE120PED, aSqlPed);
    SQL_DefinirInteiro (aE120PED, "pnCliGre", pnCliGre);
    SQL_DefinirInteiro (aE120PED, "VSNumero", VSNumero);
    
    SQL_AbrirCursor(aE120PED);
      SE (SQL_EOF(aE120PED) = 0){
          SQL_RetornarFlutuante(aE120PED, "PedAbe", nPedAbe);
      } 
    SQL_FecharCursor(aE120PED);
    SQL_Destruir(aE120PED);
    
    @ --------------------------------------------- Buscar o limite de crédito @
    SQL_Criar(aLIMITE);
    
    SQL_UsarABrangencia(aLIMITE, 0);
    SQL_UsarSQLSenior2 (aLIMITE, 0);
    
    SQL_DefinirComando (aLIMITE, aSqlLim);
    SQL_DefinirInteiro (aLIMITE, "pnCliGre", pnCliGre);
    
    SQL_AbrirCursor(aLIMITE);
      SE (SQL_EOF(aLIMITE) = 0){
          SQL_RetornarFlutuante(aLIMITE, "LIMCRE", nLimCre);
      } 
    SQL_FecharCursor(aLIMITE);
    SQL_Destruir(aLIMITE);
    
    @ ----------------------------- Realizar a conversão dos valores para alfa @
    ConverteMascara(2, nTitAbe, aTitAbe, "ZZZ.ZZZ.ZZ9,99");
    ConverteMascara(2, nPedAbe, aPedAbe, "ZZZ.ZZZ.ZZ9,99");
    ConverteMascara(2, nLimCre, aLimCre, "ZZZ.ZZZ.ZZ9,99");
    ConverteMascara(2, VSVlrLiq, aVlrLiq, "ZZZ.ZZZ.ZZ9,99");
    LimpaEspacos(aTitAbe);
    LimpaEspacos(aPedAbe);
    LimpaEspacos(aLimCre);
    LimpaEspacos(aVlrLiq);
    
    @ --------------------------------- Valida o bloqueio de limite de crédito @
    SE (VSVlrLiq > (nLimCre - nTitAbe - nPedAbe)){
        nCodRet = 1;
        aObsCom = aNomCli + " *** Bloqueio de Crédito do " + aTipBloCre + " | Vlr Limite: R$ " + aLimCre + " | Vlr Tít. Abertos: R$ " + aTitAbe + " | Ped. Abertos: R$ " + aPedAbe + " | Vlr Pedido Atual: R$ " + aVlrLiq + " ***";
    }
    
    pnCodRet = nCodRet;
}