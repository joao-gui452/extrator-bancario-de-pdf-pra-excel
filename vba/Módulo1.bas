Attribute VB_Name = "Módulo1"
Sub Gerar()

    If Dir(Range("G3").Value, vbDirectory) <> Empty Then
        Open Range("G3").Value & "\extratos.txt" For Output As 1
    
        Range("A2").Select
        
        Do While ActiveCell.Value <> ""
            Print #1, ActiveCell.Value & ";" & Cells(ActiveCell.Row, 2).Value & ";" & Cells(ActiveCell.Row, 3).Value & ";" & Cells(ActiveCell.Row, 4).Value & ";" & Cells(ActiveCell.Row, 5).Value & ";" & Cells(ActiveCell.Row, 6).Value
            Cells(ActiveCell.Row + 1, ActiveCell.Column).Select
        Loop
        
        MsgBox "Arquivo gerado com sucesso!", vbInformation, "Sucesso"
    
        Close 1
    Else
        MsgBox "Diretório " & Range("G3").Value & " da célula G3 não existe ou é inválido!"
        End
    End If

End Sub


