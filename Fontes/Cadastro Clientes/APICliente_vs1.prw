#Include "Protheus.ch"
#Include "Rest.ch"

#Define REST_INC 3 // Inclusão
#Define REST_ALT 4 // Alteração
#Define REST_EXC 5 // Exclusão

/*/{Protheus.doc} AffixCadastroClientes
Função que implementa o serviço REST para Inclusão, Alteração ou
Exclusão de Clientes (tabela SA1).
Exemplo JSON:
{
  "tabela":"SA15F0",
  "acao":1,
  "dados":[
      ["A1_COD", "12345"]  
      ["A1_NOME", "Giovanni Celestino"]
      ["A1_END", "Rua José"]
      ["A1_MUN", "Sertãozinho"]
   ]
}
@author Giovanni
@since 07/10/2025
@version 1.0
/*/


WsRestFul AffixCadastroClientes Description "API para Inclusão, Alteração ou Exclusão de Clientes"
    WsData cTabela As String // Nome da tabela (ex: SA15F0)
    WsData nAcao   As Integer // 1-Incluir, 2-Alterar, 3-Excluir
    WsMethod Post Description "Executa operação de cliente" WsSyntax "/AffixCadastroClientes"
End WsRestFul

WsMethod Post WsReceive HEADERPARAM cTabela,nAcao WsService AffixCadastroClientes
    Local cJson      := ::GetContent()       // body recebido
    Local oJson      := JsonObject():New()
    Local ret        := oJson:FromJson(cJson) // tenta converter o body
    Local aDadosJson := {}
    Local aDadosExec := {}
    Local cFilial    := ""
    Local nOper      := 0
    Local cMsgErro   := ""
    Local cResponse  := ""

    // Checando se o JSON foi convertido corretamente
    If ValType(ret) == "C"
        cResponse := '{"sucesso":false,"mensagem":"Erro ao converter JSON: ' + ret + '"}'
        Self:SetContentType("application/json")
        Self:SetResponse(cResponse)
        Return
    EndIf

    aDadosJson := oJson["dados"]
    cTabela    := AllTrim(oJson["tabela"])
    nAcao      := Val(oJson["acao"])

    // Validações básicas
    If Empty(cTabela)
        cResponse := '{"sucesso":false,"mensagem":"Campo tabela não informado"}'
        Self:SetContentType("application/json")
        Self:SetResponse(cResponse)
        Return
    EndIf

    If ValType(aDadosJson) != "A" .OR. Len(aDadosJson) == 0
        cResponse := '{"sucesso":false,"mensagem":"Campo dados inválido"}'
        Self:SetContentType("application/json")
        Self:SetResponse(cResponse)
        Return
    EndIf

    // Determina filial
    cFilial := SubStr(cTabela, 4, 3)

    // Define operação
    Do Case
        Case nAcao == 1 ; nOper := 3 // REST_INC
        Case nAcao == 2 ; nOper := 4 // REST_ALT
        Case nAcao == 3 ; nOper := 5 // REST_EXC
        Otherwise
            cResponse := '{"sucesso":false,"mensagem":"Ação inválida"}'
            Self:SetContentType("application/json")
            Self:SetResponse(cResponse)
            Return
    EndCase

    // Monta array de dados
    For Each aItem In aDadosJson
        If ValType(aItem) == "A" .AND. Len(aItem) >= 2
            AAdd(aDadosExec, {aItem[1], aItem[2], Nil, Nil})
        EndIf
    Next

    // Executa rotina automática
    Private lMsErroAuto := .F.
    MSExecAuto({|x,y| MATA010(x,y)}, aDadosExec, nOper)

    If lMsErroAuto
        If ValType(_aMsErroAuto) == "A" .AND. Len(_aMsErroAuto) > 0
            cMsgErro := _aMsErroAuto[1][2]
        Else
            cMsgErro := "Erro desconhecido ao executar operação automática."
        EndIf

        cResponse := '{"sucesso":false,"mensagem":"Falha: ' + cMsgErro + '"}'
        Self:SetContentType("application/json")
        Self:SetResponse(cResponse)
        Return
    EndIf

    // Retorno de sucesso
    cResponse := '{"sucesso":true,"mensagem":"Operação realizada com sucesso","acao_executada":' + cValToChar(nAcao) + '}'
    Self:SetContentType("application/json")
    Self:SetResponse(cResponse)
Return