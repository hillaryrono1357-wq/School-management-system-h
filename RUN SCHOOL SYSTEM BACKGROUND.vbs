Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")
base = FSO.GetParentFolderName(WScript.ScriptFullName)

If Not FSO.FileExists(base & "\node_modules\express\package.json") Then
  WshShell.Run "cmd /c cd /d """ & base & """ && npm install", 1, True
End If

If FSO.FileExists(base & "\server.port") Then FSO.DeleteFile base & "\server.port", True
cmd = "cd /d """ & base & """ && powershell -NoProfile -ExecutionPolicy Bypass -Command ""Start-Process -FilePath 'node.exe' -ArgumentList 'server.js' -WorkingDirectory '" & base & "' -WindowStyle Hidden"""
WshShell.Run "cmd /c " & cmd, 0, False

For i = 1 To 15
  If FSO.FileExists(base & "\server.port") Then Exit For
  WScript.Sleep 1000
Next

port = "3001"
If FSO.FileExists(base & "\server.port") Then
  Set f = FSO.OpenTextFile(base & "\server.port", 1)
  port = Trim(f.ReadAll)
  f.Close
End If
WshShell.Run "http://localhost:" & port, 1, False
