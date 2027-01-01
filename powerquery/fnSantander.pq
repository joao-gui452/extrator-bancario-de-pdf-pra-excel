(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado"}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Colunas Removidas3", "Personalizar", each let
    valoresDaLinha = Record.FieldValues(_),

    verificacao = List.Transform(valoresDaLinha, each try Text.Contains(_, "provisão de",Comparer.OrdinalIgnoreCase) otherwise false),

    resultado = List.AnyTrue(verificacao)
    
in
    if resultado = true then 1 else null),
    
    

    #"Personalização Adicionada" = Table.AddColumn(#"Personalização Adicionada1", "Lançamentos", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            valorComoTexto = Text.From(valorCelula),
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""),
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false),
            contemLetra = List.AnyTrue(verificacaoLetras),
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null
        in
            naoEhNuloOuVazio and contemLetra and naoEhData 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Valor Substituído" = Table.ReplaceValue(#"Personalização Adicionada",",","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Erros Removidos2" = Table.RemoveRowsWithErrors(#"Valor Substituído", {"Lançamentos"}),
    #"Personalização Adicionada5" = Table.AddColumn(#"Erros Removidos2", "Personalizar.1", each if Text.Contains([Column2], "saldo em",Comparer.OrdinalIgnoreCase) then 1 else null),
    #"Erros Substituídos" = Table.ReplaceErrorValues(#"Personalização Adicionada5", {{"Personalizar.1", null}}),
    #"Preenchido Abaixo2" = Table.FillDown(#"Erros Substituídos",{"Personalizar.1"}),
    #"Linhas Filtradas6" = Table.SelectRows(#"Preenchido Abaixo2", each ([Personalizar.1] = 1)),
    #"Colunas Removidas" = Table.RemoveColumns(#"Linhas Filtradas6",{"Personalizar.1"}),
    #"Valor Substituido"= Table.ReplaceValue(#"Colunas Removidas",",","",Replacer.ReplaceText,{"Column2"}),

    #"Personalização Adicionada2" = Table.AddColumn(#"Valor Substituido", "Personalizar.2", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _),
            ehTexto = Value.Is(valorCelula, type text)
        in
            ehTexto and Text.Contains(valorCelula, ",")
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),

    #"Preenchido Abaixo1" = Table.FillDown(#"Personalização Adicionada2",{"Personalizar"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Preenchido Abaixo1", each ([Personalizar] = null)),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Linhas Filtradas3",{"Personalizar"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Removidas2",{{"Column1", type date}}),
    #"Erros Substituídos1" = Table.ReplaceErrorValues(#"Tipo Alterado2", {{"Column1", null}}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Substituídos1", each ([Personalizar.2] <> null)),
    #"Preenchido Abaixo" = Table.FillDown(#"Linhas Filtradas1",{"Column1"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Preenchido Abaixo",{{"Column5", Currency.Type}, {"Column6", Currency.Type}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column5"}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Erros Removidos", {"Column6","Lançamentos"}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Erros Removidos1",{"Column4", "Column3", "Column5", "Column6", "Column2", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Removidas1", each ([Lançamentos] <> null and [Lançamentos] <> "0,00")),
    #"Linhas Filtradas4" = Table.SelectRows(#"Linhas Filtradas2", each not Text.Contains([Lançamentos], "saldo em",Comparer.OrdinalIgnoreCase)),
    #"Valor Substituído1" = Table.ReplaceValue(#"Linhas Filtradas4","#(lf)","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Valor Substituído2" = Table.ReplaceValue(#"Valor Substituído1","#(cr)","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Valor Substituído2",{{"Personalizar.2", "Valor"}}),
    #"Linhas Filtradas5" = Table.SelectRows(#"Colunas Renomeadas", each ([Column1] <> null)),
    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Linhas Filtradas5",{{"Valor", Currency.Type}}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Tipo Alterado3", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Personalização Adicionada4" = Table.AddColumn(#"Personalização Adicionada3", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada4",{"Column1", "Lançamentos","Débito" ,"Crédito" , "Valor"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Reordenadas",{{"Column1", "Data"}})
in
    #"Colunas Renomeadas1"
