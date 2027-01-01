(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Table")),
    #"Data Expandida" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandida",{"Id", "Name", "Kind"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"Colunas Removidas",{{"Column1", type date}}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Column1"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Erros Removidos1", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> "" and not Text.Contains(valorComoTexto,"saldo",Comparer.OrdinalIgnoreCase)  ), // Auto explicativo
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Linhas Filtradas1" = Table.SelectRows(#"Personalização Adicionada", each ([Personalizar] <> null)),


    #"Personalização Adicionada1" = Table.AddColumn(#"Linhas Filtradas1", "Personalizar.1", each let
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
    #"Tipo Alterado3" = Table.TransformColumnTypes(#"Personalização Adicionada1",{{"Personalizar.1", Currency.Type}}),
    #"Personalização Adicionada2" = Table.AddColumn(#"Tipo Alterado3", "Débito", each if [Personalizar.1] < 0 then [Personalizar.1] else null),
    #"Personalização Adicionada3" = Table.AddColumn(#"Personalização Adicionada2", "Crédito", each if [Personalizar.1] > 0 then [Personalizar.1] else null),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Personalização Adicionada3",{{"Personalizar.1", "Valor"}, {"Personalizar", "Lançamentos"}, {"Column1", "Data"}}),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Colunas Renomeadas",{"Column2", "Column3", "Column4", "Column5", "Column6"}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Removidas1",{"Data", "Lançamentos", "Débito", "Crédito", "Valor"})
in
    #"Colunas Reordenadas"
