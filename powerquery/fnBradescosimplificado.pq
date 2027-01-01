(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Coluna Condicional Adicionada" = Table.AddColumn(Origem, "Personalizado", each if Text.Contains([Id], "Table") then 1 else 0),
    #"Linhas Filtradas" = Table.SelectRows(#"Coluna Condicional Adicionada", each [Personalizado] = 1),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Personalizado", "Id", "Name", "Kind", "Column3", "Column6"}),
    #"Valor Substituído" = Table.ReplaceValue(#"Colunas Removidas","#(lf)","",Replacer.ReplaceText,{"Column2"}),
    #"Preenchido Abaixo" = Table.FillDown(#"Valor Substituído",{"Column1"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Preenchido Abaixo",{{"Column5", Currency.Type}, {"Column4", Currency.Type}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado", "Personalizar", each if [Column4] = null then -[Column5] else [Column4]),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Personalização Adicionada",{{"Column1", type date}}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Tipo Alterado1",{{"Column1", "Data"}, {"Column2", "Lançamentos"}, {"Column4", "Crédito"}, {"Column5", "Débito"}, {"Personalizar", "Valor"}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Colunas Renomeadas", {"Data"}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Erros Removidos", "Personalizar", each if [Crédito] <> null and [Débito] <> null then 1 else 0),
    #"Linhas Filtradas1" = Table.SelectRows(#"Personalização Adicionada1", each ([Personalizar] = 0)),
    #"Linhas Filtradas2" = Table.SelectRows(#"Linhas Filtradas1", each not Text.Contains([Lançamentos], "saldo", Comparer.OrdinalIgnoreCase )),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Linhas Filtradas2",{"Personalizar"}),
    #"Linhas Filtradas3" = Table.SelectRows(#"Colunas Removidas1", each ([Valor] <> null))
in
    #"Linhas Filtradas3"
