import "dart:io";
import "package:ffigen/ffigen.dart";
import "package:path/path.dart" as path;

void main(List<String> args) async {
  final Directory repoDir = Directory.fromUri(Platform.script.resolve("../gomuks"));

  print("Generating FFI Bindings...");

  int? parseVersion(String name) {
    final RegExpMatch? match = RegExp(r"^(\d+)(?:\.(\d+))?(?:\.(\d+))?$").firstMatch(name);
    
    if (match == null) {
      return null;
    }

    final int major = int.tryParse(match.group(1)!) ?? 0;
    final int minor = int.tryParse(match.group(2) ?? "0") ?? 0;
    final int patch = int.tryParse(match.group(3) ?? "0") ?? 0;
    return major * 10000 + minor * 100 + patch; //Single number to compare versions based on integer math
  }

  final Directory gccBaseDir = Directory("/usr/lib/gcc/x86_64-pc-linux-gnu");
  String? latestGccIncludePath;

  if (await gccBaseDir.exists()) {
    final Iterable<Directory> entries = gccBaseDir.listSync().whereType<Directory>();
    
    final List<Directory> versionDirs = entries.where((dir) {
      final String name = path.basename(dir.path);
      return parseVersion(name) != null;
    }).toList();

    if (versionDirs.isNotEmpty) {
      versionDirs.sort((a, b) {
        final int verA = parseVersion(path.basename(a.path))!;
        final int verB = parseVersion(path.basename(b.path))!;
        return verB.compareTo(verA); // Descending
      });

      final Directory latestDir = versionDirs.first;
      latestGccIncludePath = path.join(latestDir.path, "include");
      print("Successfully detected GCC version: ${path.basename(latestDir.path)} -> Using: $latestGccIncludePath");
    } else {
      print("!Warning!: No GCC version directories found in ${gccBaseDir.path}");
    }
  } else {
    print("!Warning!: GCC base directory not found at ${gccBaseDir.path}");
  }

  final List<String> systemIncludePaths = <String>[];

  if (latestGccIncludePath != null) {
    systemIncludePaths.add(latestGccIncludePath);
    systemIncludePaths.add(path.dirname(latestGccIncludePath)); 
  }

  final Directory clangDir = Directory("/usr/lib/clang");
  if (await clangDir.exists()) {
    final List<Directory> clangEntries = clangDir.listSync().whereType<Directory>().toList();
    if (clangEntries.isNotEmpty) {
      clangEntries.sort((a, b) {
        final verA = parseVersion(path.basename(a.path)) ?? 0;
        final verB = parseVersion(path.basename(b.path)) ?? 0;
        return verB.compareTo(verA);
      });
      systemIncludePaths.add(path.join(clangEntries.first.path, "include"));
    }
  }

//Standard Paths
  systemIncludePaths.addAll([
    "/usr/include",
    "/usr/include/x86_64-linux-gnu",
    "/usr/local/include",
  ]);

  final String? libclangPath = Platform.environment["LIBCLANG_PATH"];
  
  FfiGenerator(
    output: Output(
      dartFile: Platform.script.resolve("../lib/src/third_party/gomuks.g.dart"),
    ),
    headers: Headers(
      entryPoints: [File(path.join(repoDir.path, "pkg", "ffi", "gomuksffi.h")).uri],
      compilerOptions: [
        "--no-warnings",
        "-target", "x86_64-pc-linux-gnu",
        ...systemIncludePaths.map((path) => "-I$path"),
      ],
    ),
    functions: Functions.includeAll,
  ).generate(
    libclangDylib: libclangPath == null
        ? null
        : Uri.file(path.join(libclangPath, "libclang.so")),
  );
  
  print("Done!");
}