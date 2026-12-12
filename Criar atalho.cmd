@echo off
rem Cria o atalho "Planner" na Area de Trabalho e no menu Iniciar. Ele abre o index.html desta pasta em janela propria.
rem Nao instala nada. Se mudar a pasta de lugar, rode de novo.
set "PASTA=%~dp0"
set "ESTE=%~f0"
powershell -NoProfile -Command "& ([scriptblock]::Create(([IO.File]::ReadAllText($env:ESTE) -split '(?m)^#PS#\r?$',2)[1]))"
if not defined SEM_PAUSA pause
exit /b

#PS#
$ErrorActionPreference = 'Stop'
$nav = 'Microsoft\Edge\Application\msedge.exe','Google\Chrome\Application\chrome.exe' | ForEach-Object {
  $e = $_; ${env:ProgramFiles(x86)},$env:ProgramFiles,$env:LOCALAPPDATA | ForEach-Object { Join-Path $_ $e }
} | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $nav) { throw 'Edge ou Chrome nao encontrado.' }

$atalhos = 'Desktop','Programs' | ForEach-Object { Join-Path ([Environment]::GetFolderPath($_)) 'Planner.lnk' }
foreach ($lnk in $atalhos) {
  $a = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
  $a.TargetPath = $nav
  $a.Arguments = '--app=' + ([uri]($env:PASTA + 'index.html')).AbsoluteUri
  $a.IconLocation = $env:PASTA + 'xicara.ico'
  $a.WorkingDirectory = $env:PASTA
  $a.Save()
}
'Atalho criado na Area de Trabalho e no menu Iniciar.'

# O navegador manda para a barra de tarefas um icone de 16 px esticado. Se o atalho tiver o mesmo
# AppUserModelID da janela, o Windows usa o .ico do atalho, nitido. O ID depende do perfil do
# navegador, entao abrimos o planner uma vez para ler. Se isto falhar, o atalho funciona igual.
try {
  Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public static class Barra {
  [StructLayout(LayoutKind.Sequential, Pack=4)] public struct Chave { public Guid f; public uint p; }
  [StructLayout(LayoutKind.Sequential)] public struct Valor { public ushort t, a, b, c; public IntPtr p, q; }
  [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  public interface Loja { void GetCount(out uint c); void GetAt(uint i, out Chave k); void GetValue(ref Chave k, out Valor v); void SetValue(ref Chave k, ref Valor v); void Commit(); }
  delegate bool Cada(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(Cada f, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("shell32.dll", PreserveSig=false)] static extern void SHGetPropertyStoreForWindow(IntPtr h, ref Guid g, [MarshalAs(UnmanagedType.Interface)] out Loja o);
  [DllImport("shell32.dll", CharSet=CharSet.Unicode, PreserveSig=false)] static extern void SHGetPropertyStoreFromParsingName(string p, IntPtr b, uint f, ref Guid g, [MarshalAs(UnmanagedType.Interface)] out Loja o);
  static Chave Id = new Chave { f = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"), p = 5 };
  static Guid G = typeof(Loja).GUID;
  public static IntPtr Janela;
  public static string Ler() {
    string achou = null;
    EnumWindows((h, l) => {
      var s = new StringBuilder(64); GetWindowText(h, s, 64);
      if (s.ToString() != "Planner") return true;
      try { Loja o; Valor v; SHGetPropertyStoreForWindow(h, ref G, out o); o.GetValue(ref Id, out v);
        var id = v.t == 31 ? Marshal.PtrToStringUni(v.p) : "";
        if (id.Contains("index.html")) { achou = id; Janela = h; return false; } } catch { }
      return true;
    }, IntPtr.Zero);
    return achou;
  }
  public static void Fechar() { PostMessage(Janela, 0x10, IntPtr.Zero, IntPtr.Zero); }
  public static void Gravar(string lnk, string id) {
    Loja o; SHGetPropertyStoreFromParsingName(lnk, IntPtr.Zero, 2, ref G, out o);
    var v = new Valor { t = 31, p = Marshal.StringToCoTaskMemUni(id) };
    o.SetValue(ref Id, ref v); o.Commit(); Marshal.ReleaseComObject(o);
  }
}
"@
  $id = [Barra]::Ler(); $aberta = [bool]$id
  if (-not $aberta) {
    Start-Process -FilePath $atalhos[0]
    for ($i = 0; $i -lt 40 -and -not $id; $i++) { Start-Sleep -Milliseconds 500; $id = [Barra]::Ler() }
  }
  if (-not $id) { throw 'a janela nao abriu a tempo' }
  if (-not $aberta) { [Barra]::Fechar() }
  foreach ($lnk in $atalhos) { [Barra]::Gravar($lnk, $id) }
  if ($aberta) { 'Icone da barra de tarefas ajustado. Feche o planner e abra de novo pelo atalho.' }
  else { 'Icone da barra de tarefas ajustado. Pode abrir o planner pelo atalho.' }
} catch { "O atalho funciona, mas o icone da barra de tarefas pode ficar sem nitidez: $($_.Exception.Message)" }
