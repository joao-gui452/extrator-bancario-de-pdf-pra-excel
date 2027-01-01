(CaminhoArquivo as text) =>
let
    Origem = Pdf.Tables(File.Contents(CaminhoArquivo), [Implementation="1.3"]),
    #"Linhas Filtradas" = Table.SelectRows(Origem, each ([Kind] = "Page")),
    #"Data Expandido" = Table.ExpandTableColumn(#"Linhas Filtradas", "Data", {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9"}, {"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9"}),
    #"Colunas Removidas" = Table.RemoveColumns(#"Data Expandido",{"Id", "Name", "Kind"}),
    #"Personalização Adicionada5" = Table.AddColumn(#"Colunas Removidas", "Personalizar", each if Text.Contains([Column4],",") = true then [Column4] else Text.Replace([Column4], ".", ",")),
    #"Colunas Removidas3" = Table.RemoveColumns(#"Personalização Adicionada5",{"Column4"}),
    #"Colunas Renomeadas1" = Table.RenameColumns(#"Colunas Removidas3",{{"Personalizar", "Column4"}}),
    #"Colunas Reordenadas2" = Table.ReorderColumns(#"Colunas Renomeadas1",{"Column1", "Column2", "Column3", "Column4", "Column5", "Column6", "Column7", "Column8", "Column9"}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Colunas Reordenadas2", "Personalizar", each let
    recordAtual = _,
    nomesColunas = Record.FieldNames(recordAtual),
    // Criamos a lista de letras que queremos procurar
    listaLetras = {"a".."z"} & {"A".."Z"},

    colunasCandidatas = List.Select(nomesColunas, each
        let
            valorCelula = Record.Field(recordAtual, _), // Base de Dados
            valorComoTexto = Text.From(valorCelula), // Garantir que seja texto
            naoEhNuloOuVazio = (valorCelula <> null and valorComoTexto <> "" and valorComoTexto <> "Crédito" and valorComoTexto <> "Débito" and valorComoTexto <> "Entrada" and valorComoTexto <> "Saída"), // NULL, vazio, crédito ou débito
            verificacaoLetras = List.Transform(listaLetras, each try Text.Contains(valorComoTexto, _) otherwise false), //Verifica se te alguma letra da listaLetras
            contemLetra = List.AnyTrue(verificacaoLetras), //anyTrue da verificação de letras
            naoEhData = try Date.From(valorComoTexto, "pt-BR") otherwise null = null, // Garante que não seja data
            naoEhValor = not (try Text.Contains(valorComoTexto, ",") otherwise false) // Garante que não seja confundido com um valor
        in
            naoEhNuloOuVazio and contemLetra and naoEhData and naoEhValor 
    )
in
    if List.Count(colunasCandidatas) > 0 then Record.Field(_, colunasCandidatas{0}) else null),
    #"Personalização Adicionada2" = Table.AddColumn(#"Personalização Adicionada1", "Personalizar.1", each let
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
    #"Colunas Reordenadas1" = Table.ReorderColumns(#"Personalização Adicionada2",{"Column1", "Column2", "Column3", "Column4", "Personalizar", "Personalizar.1", "Column5", "Column6", "Column7", "Column8", "Column9"}),
    #"Colunas Removidas2" = Table.RemoveColumns(#"Colunas Reordenadas1",{"Column3", "Column4"}),
    #"Colunas Renomeadas2" = Table.RenameColumns(#"Colunas Removidas2",{{"Personalizar", "Column3"}, {"Personalizar.1", "Column4"}}),
    #"Valor Substituído" = Table.ReplaceValue(#"Colunas Renomeadas2","#(lf)"," ",Replacer.ReplaceText,{"Column3"}),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Valor Substituído",{{"Column1", type date}}),
    #"Erros Removidos5" = Table.RemoveRowsWithErrors(#"Tipo Alterado", {"Column1"}),
    #"Personalização Adicionada6" = Table.AddColumn(#"Erros Removidos5", "Personalizar", each if [Column1] <> null then 1 else null),
    #"Preenchido Abaixo" = Table.FillDown(#"Personalização Adicionada6",{"Personalizar"}),
    #"Linhas Filtradas2" = Table.SelectRows(#"Preenchido Abaixo", each ([Personalizar] = 1)),
    #"Colunas Removidas4" = Table.RemoveColumns(#"Linhas Filtradas2",{"Personalizar"}),
    #"Cabeçalho Removido" = Table.SelectRows(#"Colunas Removidas4", each 
    not Text.Contains([Column3] ?? "", "Extrato de conta corrente") and
    not Text.Contains([Column3] ?? "", "Período") and
    not Text.Contains([Column3] ?? "", "Emitido em") and
    not Text.Contains([Column3] ?? "", "DATA") and
    not Text.Contains([Column3] ?? "", "Página") and
    not Text.Contains([Column3] ?? "", "DESCRIÇÃO")
),
// ── NOVO: agrupar fragmentos ──────────────────────────────────────────────

#"Índice Adicionado" = Table.AddIndexColumn(#"Cabeçalho Removido", "Índice", 0, 1, Int64.Type),
#"Linhas Filtradas3" = Table.SelectRows(#"Índice Adicionado", each ([Column3] <> null or [Column1] <> null)),
#"Delimitador Marcado" = Table.AddColumn(#"Linhas Filtradas3", "FimGrupo", each
    if [Column3] = null then null else 
    if (Text.Contains([Column3], "Pix") or 
    Text.Contains([Column3], "Rendimento") or 
    Text.Contains([Column3], "Transferência") or 
    Text.Contains([Column3], "Mastercard") or 
    Text.Contains([Column3], "Pagamento") or 
    Text.Contains([Column3], "Visa") or
    Text.Contains([Column3], "Elo") or
    Text.Contains([Column3], "Maestro") or  
    Text.Contains([Column3], "American Express") or  
    Text.Contains([Column3], "Antecipação"))
    then [Índice] 
    else if [Column3] = "Tarifa"
    then [Índice]
    else null),

#"FillUp Grupo" = Table.FillUp(#"Delimitador Marcado", {"FimGrupo"}),
    #"Tipo Alterado2" = Table.TransformColumnTypes(#"FillUp Grupo",{{"Column1", type date}}),
    #"Erros Removidos3" = Table.RemoveRowsWithErrors(#"Tipo Alterado2", {"Column1"}),
    #"Erros Removidos4" = Table.RemoveRowsWithErrors(#"Erros Removidos3", {"FimGrupo"}),

// Linhas que sobraram sem grupo (cabeçalho/rodapé do PDF) são descartadas
#"Linhas Sem Grupo Removidas" = Table.SelectRows(#"Erros Removidos4", each [FimGrupo] <> null),
    #"Agrupado" = Table.Group(#"Linhas Sem Grupo Removidas", {"FimGrupo"}, {
    {"Column1", each List.First(List.RemoveNulls([Column1])), type any},
    {"Column2", each List.First(List.RemoveNulls([Column2])), type any},
    {"Column3", each Text.Combine(List.RemoveNulls([Column3]
        
    ), " "), type text},
    {"Column4", each List.First(List.RemoveNulls([Column4])), type any},
    {"Column5", each List.First(List.RemoveNulls([Column5])), type any},
    {"Column6", each List.First(List.RemoveNulls([Column6])), type any},
    {"Column7", each List.First(List.RemoveNulls([Column7])), type any},
    {"Column8", each List.First(List.RemoveNulls([Column8])), type any},
    {"Column9", each List.First(List.RemoveNulls([Column9])), type any}
}),
#"FimGrupo Removido" = Table.RemoveColumns(#"Agrupado", {"FimGrupo"}),
// ... resto do seu código continua igual
        #"Erros Removidos" = Table.RemoveRowsWithErrors(#"FimGrupo Removido", {"Column1"}),
            #"Valor Substituído1" = Table.ReplaceValue(#"Erros Removidos"," R$ ","",Replacer.ReplaceText,{"Column4"}),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Valor Substituído1",{{"Column4", Currency.Type}, {"Column1", type date}}),
    #"Erros Removidos1" = Table.RemoveRowsWithErrors(#"Tipo Alterado1", {"Column4"}),
    #"Personalização Adicionada" = Table.AddColumn(#"Erros Removidos1", "Valor", each if [Column4] < 0 then [Column4] else if [Column2] = "Entrada" then [Column4] else if [Column2] = "Saída" then  -[Column4] else if [Column2] = "Crédito" then [Column4] else if [Column2] = "Débito" then  -[Column4] else null),
    #"Erros Removidos2" = Table.RemoveRowsWithErrors(#"Personalização Adicionada", {"Valor"}),
    #"Linhas Filtradas1" = Table.SelectRows(#"Erros Removidos2", each ([Valor] <> null)),
    #"Personalização Adicionada4" = Table.AddColumn(#"Linhas Filtradas1", "Débito", each if [Valor] < 0 then [Valor] else null),
    #"Personalização Adicionada3" = Table.AddColumn(#"Personalização Adicionada4", "Crédito", each if [Valor] > 0 then [Valor] else null),
    #"Colunas Removidas1" = Table.RemoveColumns(#"Personalização Adicionada3",{"Column2", "Column5", "Column6", "Column7", "Column8", "Column9", "Column4"}),
    #"Colunas Renomeadas" = Table.RenameColumns(#"Colunas Removidas1",{{"Column3", "Lançamentos"}, {"Column1", "Data"}}),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Colunas Renomeadas",{"Data", "Lançamentos", "Débito", "Crédito", "Valor"})
in
    #"Colunas Reordenadas"
