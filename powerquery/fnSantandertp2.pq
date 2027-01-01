(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each ([Personalizado] = 1)),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9", "Column10", "Column11", "Column12", "Column13"}),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind", "Personalizado"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Colunas Removidas3", "Lançamentos", each let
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
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null,
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false)
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Personalização Adicionada5" = Table.AddColumn(#"Personalização Adicionada", "Personalizar.1", each if Text.Contains([Column2], "saldo anterior",Comparer.OrdinalIgnoreCase) then 1 else null),
    #"Valor Substituído" = Table.ReplaceValue(#"Personalização Adicionada5","#(lf)"," ",Replacer.ReplaceText,{"Lançamentos"}),
    #"Erros Substituídos" = Table.ReplaceErrorValues(#"Valor Substituído", {{"Personalizar.1", null}}),
    #"Preenchido Abaixo2" = Table.FillDown(#"Erros Substituídos",{"Personalizar.1"}),
    #"Linhas Filtradas6" = Table.SelectRows(#"Preenchido Abaixo2", each ([Personalizar.1] <> 1)),
    #"Colunas Removidas" = Table.RemoveColumns(#"Linhas Filtradas6",{"Personalizar.1"}),

    #"Personalização Adicionada2" = Table.AddColumn(#"Colunas Removidas", "Personalizar.2", each let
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

    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Personalização Adicionada2",{{"Column1", type date}}),
    #"Erros Removidos2" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Column1"}),
    #"Preenchido Abaixo" = Table.FillDown(#"Erros Removidos2",{"Column1"}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Preenchido Abaixo", {"Column6","Lançamentos"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos1", each ([Personalizar.2] <> null)),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas1",{"Column4", "Column3", "Column5", "Column6", "Column2", "Column10", "Column11", "Column7", "Column8", "Column9", "Column12", "Column13"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Colunas Removidas1", each ([Lançamentos] <> null and [Lançamentos] <> "0,00")),
    #"Linhas Filtradas4" = Table.SelectRows(#"Linhas Filtradas2", each not Text.Contains([Lançamentos], "saldo anterior",Comparer.OrdinalIgnoreCase)),
    #"Linhas Filtradas7" = Table.SelectRows(#"Linhas Filtradas4", each not Text.Contains([Lançamentos], "saldo disponível",Comparer.OrdinalIgnoreCase)),
    #"Valor Substituído1" = Table.ReplaceValue(#"Linhas Filtradas7","#(lf)","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Valor Substituído2" = Table.ReplaceValue(#"Valor Substituído1","#(cr)","",Replacer.ReplaceText,{"Lançamentos"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Valor Substituído2",{{"Personalizar.2", "Valor"}}),
    #"Linhas Filtradas5" = Table.SelectRows(#"Colunas Renomeadas", each ([Column1] <> null)),
    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Linhas Filtradas5",{{"Valor", Currency.Type}}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Tipo Alterado3", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Personalização Adicionada4" = Table.AddColumn(#"Personalização Adicionada3", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada4",{"Column1", "Lançamentos","Débito" ,"Crédito" , "Valor"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Reordenadas",{{"Column1", "Data"}}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Colunas Renomeadas1", each ([Valor] <> 0))
in
    #"Linhas Filtradas3"
