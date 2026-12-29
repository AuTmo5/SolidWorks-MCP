using System.Diagnostics;
using System.Runtime.InteropServices;
using SolidWorks.Interop.sldworks;
using Environment = System.Environment;

/// <summary>Eligibility for a test, not a certification of the native Boundary editor.</summary>
public static class SolidWorksRevisionCompatibility
{
    public static bool SupportsBoundarySavedReadback(string? revision) =>
        Version.TryParse(revision, out var value) && value.Major == 33 && value.Minor == 5 && value.Build == 0;
}

internal sealed partial class SolidWorksComExecutor
{
    // A COM activation can start an extra -Embedding instance with different TEMP and
    // startup dialogs. Only bind to a running object on the worker STA, never activate.
    [DllImport("oleaut32.dll", PreserveSig = false)]
    private static extern void GetActiveObject(ref Guid classId, IntPtr reserved,
        [MarshalAs(UnmanagedType.IUnknown)] out object result);

    private static SldWorks AttachRunning(bool requireEmpty = true)
    {
        var processes = Process.GetProcessesByName("SLDWORKS");
        try
        {
            if (processes.Length != 1)
                throw new InvalidOperationException($"SW_SESSION_COUNT：检测到 {processes.Length} 个实例。请先手动打开且只保留一个 SolidWorks 2025 SP05 实例。");
            var process = processes[0];
            if (Environment.GetEnvironmentVariable("SW_PERSONAL_EXPECTED_PID") is { } expected &&
                (!int.TryParse(expected, out var pid) || pid != process.Id))
                throw new InvalidOperationException("SW_SESSION_CHANGED：指定实例已改变，不自动改连。");
            var clsid = Type.GetTypeFromProgID("SldWorks.Application.33", true)!.GUID;
            GetActiveObject(ref clsid, IntPtr.Zero, out var running);
            var app = (SldWorks)running;
            if (process.HasExited || app.GetProcessID() != process.Id || app.RevisionNumber() != "33.5.0")
                throw new InvalidOperationException("SW_SESSION_MISMATCH：进程或版本不符，要求 2025 SP05 (33.5.0)。");
            if (requireEmpty)
            {
                app.GetRunningCommandInfo(out _, out _, out var ui);
                if (ui || app.GetDocumentCount() != 0 || app.IActiveDoc2 is not null)
                    throw new InvalidOperationException("SW_SESSION_BUSY：已有文档或活动命令，请先完成当前工作。未操作已有文档。");
            }
            return app;
        }
        catch (COMException ex) when (ex.HResult == unchecked((int)0x800401E3))
        {
            throw new InvalidOperationException("SW_NOT_READY：当前实例未就绪或不可访问；请确认软件已正常启动，且与客户端权限相同。", ex);
        }
        finally { foreach (var process in processes) process.Dispose(); }
    }
}
