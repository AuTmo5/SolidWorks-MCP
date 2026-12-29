using System.Text.RegularExpressions;

namespace CadModeling.Core;

public static class PersonalOutputs
{
    public static void RequireNew(string path)
    {
        if (Path.Exists(path))
            throw new IOException($"输出已存在，请使用新版本路径：{path}");
    }

    public static void WriteNew(string path, string content)
    {
        using var stream = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None);
        using var writer = new StreamWriter(stream);
        writer.Write(content);
    }

    // Select one revision for the entire group. A plan does not reserve disk paths.
    public static (string Native, string[] Exports) NextRevision(string native, string[]? exports)
    {
        int highest = 0;
        var paths = new[] { native }.Concat(exports ?? []).Select(path =>
        {
            if (!Path.IsPathFullyQualified(path))
                throw new ArgumentException("自动版本号需要绝对输出路径。");
            var directory = Path.GetDirectoryName(Path.GetFullPath(path))!;
            var stem = Path.GetFileNameWithoutExtension(path);
            var suffix = Regex.Match(stem, @"_V([0-9]+)$", RegexOptions.IgnoreCase);
            if (suffix.Success)
            {
                highest = Math.Max(highest, int.Parse(suffix.Groups[1].Value));
                stem = stem[..suffix.Index];
            }
            if (string.IsNullOrWhiteSpace(stem)) throw new ArgumentException("请提供非空文件名。");
            if (Directory.Exists(directory))
            {
                var pattern = new Regex("^" + Regex.Escape(stem) + @"_V([0-9]+)(?:[._]|$)", RegexOptions.IgnoreCase);
                foreach (var entry in Directory.EnumerateFileSystemEntries(directory))
                {
                    var match = pattern.Match(Path.GetFileName(entry));
                    if (match.Success) highest = Math.Max(highest, int.Parse(match.Groups[1].Value));
                }
            }
            return (directory, stem, extension: Path.GetExtension(path));
        }).ToArray();
        int next = checked(highest + 1);
        var result = paths.Select(p => Path.Combine(p.directory, $"{p.stem}_V{next}{p.extension}")).ToArray();
        return (result[0], result[1..]);
    }
}
