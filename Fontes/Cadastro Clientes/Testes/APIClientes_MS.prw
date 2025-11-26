#Include "protheus.ch"
#Include "restful.ch"

/*/{Protheus.doc} APICliente
Função de API REST para cadastro, alteração ou exclusão de cliente.
Recebe um JSON via POST contendo:
{
    "tabela": "SA1",
    "acao": 1, // 1-Incluir, 2-Alterar, 3-Excluir
    "dados": [
        ["A1_COD", "000001"],
        ["A1_NOME", "CLIENTE TESTE"]
    ]
}
Retorna mensagens padronizadas em JSON.
@type RESTful
@author Giovanni
@since 27/10/2025
/*/
User Function APICliente()
    Local oJson      := Nil
    Local cTabela    := ""
    Local aCampos    := {}
    Local nAcao      := 0
    Local oRetorno   := FWJsonObject():New()

    // --- Recebe e valida o JSON do POST ---
    oJson := FWJsonObject():New(FWGetJson())

    If !oJson:Has("tabela")
        FWSetStatus(400)
        oRetorno:Add("erro", "Campo 'tabela' é obrigatório.")
        Return oRetorno
    EndIf

    If !oJson:Has("dados")
        FWSetStatus(400)
        oRetorno:Add("erro", "Campo 'dados' é obrigatório.")
        Return oRetorno
    EndIf

    If !oJson:Has("acao")
        FWSetStatus(400)
        oRetorno:Add("erro", "Campo 'acao' é obrigatório.")
        Return oRetorno
    EndIf

    // --- Atribui os valores recebidos ---
    cTabela := AllTrim(oJson:GetValue("tabela"))
    aCampos := oJson:GetValue("dados")
    nAcao   := Val(oJson:GetValue("acao"))

    // --- Chama a função responsável pela gravação ---
    If !GravaCliente(cTabela, aCampos, nAcao)
        FWSetStatus(500)
        oRetorno:Add("erro", "Erro ao processar cliente.")
        Return oRetorno
    EndIf

    // --- Mensagem de sucesso conforme ação ---
    FWSetStatus(200)
    Do Case
        Case nAcao == 1
            oRetorno:Add("mensagem", "Cliente incluído com sucesso.")
        Case nAcao == 2
            oRetorno:Add("mensagem", "Cliente alterado com sucesso.")
        Case nAcao == 3
            oRetorno:Add("mensagem", "Cliente excluído com sucesso.")
    EndCase

Return oRetorno



// FUNCAO AUXILIAR: GravaCliente

Static Function GravaCliente(cTabela, aCampos, nAcao)
    Local lSucesso := .T.
    Local aCampo   := {}
    Local cOperacao := ""

    // --- Valida se a tabela existe ---
    If !FWIsTable(cTabela)
        ConOut("Tabela " + cTabela + " não encontrada no dicionário.")
        Return .F.
    EndIf

    // --- Define a operação conforme ação ---
    Do Case
        Case nAcao == 1
            cOperacao := "INCLUI"
        Case nAcao == 2
            cOperacao := "ALTERA"
        Case nAcao == 3
            cOperacao := "EXCLUI"
        Otherwise
            ConOut("Ação inválida: " + Str(nAcao))
            Return .F.
    EndCase

    // --- Inicia a operação ---
    If !MsExecAuto(cTabela, cOperacao)
        ConOut("Erro ao iniciar operação '" + cOperacao + "' na tabela " + cTabela)
        Return .F.
    EndIf

    // --- Preenche os campos recebidos ---
    For Each aCampo In aCampos
        If Len(aCampo) >= 2
            &(cTabela + "->" + AllTrim(aCampo[1])) := aCampo[2]
        EndIf
    Next

    // --- Executa a gravação ou exclusão ---
    If !MsExecAuto(cTabela, "GRAVA")
        ConOut("Erro ao gravar operação '" + cOperacao + "' na tabela " + cTabela)
        lSucesso := .F.
    EndIf

Return lSucesso

