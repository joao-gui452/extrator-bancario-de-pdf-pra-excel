(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind", "Column1"}),
    #"Personalização Adicionada3" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> ""), // Auto explicativo
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Personalização Adicionada3", {"Personalizar"}),


    #"Personalização Adicionada4" = Table.AddColumn(#"Erros Removidos1", "Personalizar.1", each let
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
    #"Colunas Removidas2" = Table.RemoveColumns(#"Personalização Adicionada4",{"Column3", "Column4", "Column5", "Column6", "Column7"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Removidas2",{{"Column2", type date}}),
    #"Erros Removidos" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Column2"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos", each ([Column2] <> null) and ([Personalizar] <> null)),

    #"Dividir Coluna por Delimitador" = Table.SplitColumn(#"Linhas Filtradas1", "Personalizar.1", Splitter.SplitTextByEachDelimiter({" "}, QuoteStyle.Csv, false), {"Column4.1", "Column4.2"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Dividir Coluna por Delimitador",{{"Column4.2", Currency.Type}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado", "Valor", each if [Column4.1] = "+" then [Column4.2] else -[Column4.2]),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Personalização Adicionada",{"Column4.1", "Column4.2"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Colunas Removidas1",{{"Column2", type date}}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Tipo Alterado1", "Débito", each if [Valor] <0 then -[Valor] else null),
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada1", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada2",{"Column2", "Personalizar", "Débito", "Crédito", "Valor"}),
    #"Valor Substituído" = Table.ReplaceValue(#"Colunas Reordenadas","#(lf)"," ",Replacer.ReplaceText,{"Personalizar"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Valor Substituído",{{"Personalizar", "Lançamentos"}, {"Column2", "Data"}})
in
    #"Colunas Renomeadas"
