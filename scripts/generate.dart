import "dart:io";

import "package:ffigen/ffigen.dart";
import "package:http/http.dart";
import "package:path/path.dart";
import "package:nexus/helpers/extensions/get_xcode_sdk.dart";

void main(List<String> args) async {
  print("Downloading emoji list...");

  final response = await get(
    .https("github.com", "github/gemoji/raw/refs/heads/master/db/emoji.json"),
  );

  if (response.statusCode != 200) {
    throw Exception("Failed to load emoji data");
  }

  await File.fromUri(Platform.script.resolve("../assets/bundled/emoji.json"))
      .writeAsString(response.body);

  print("Emoji list written!");

  final repoDir = Directory.fromUri(Platform.script.resolve("../gomuks"));

  print("Generating FFI bindings...");

  final libclangPath = Platform.environment["LIBCLANG_PATH"];
  FfiGenerator(
    output: .new(
      dart: .new(
        path: Platform.script.resolve("../lib/src/third_party/gomuks.g.dart"),
      ),
    ),
    visitors: [.new(func: (node) => node.isIncluded = true)],
    input: .new(
      entryPoints: [File(join(repoDir.path, "pkg", "ffi", "gomuksffi.h")).uri],
      compilerOptions: [
        "--no-warnings",
        if (Platform.isMacOS) "-I${await getXCodeTool()}/usr/include",
      ],
    ),
  ).generate(
    libclangDylib: libclangPath == null
        ? null
        : Uri.file(
            join(
              libclangPath,
              "libclang.${(Platform.isLinux || Platform.isAndroid)
                  ? "so"
                  : Platform.isMacOS
                  ? "dylib"
                  : Platform.isWindows
                  ? "dll"
                  : throw UnsupportedError("Unsupported Platform")}",
            ),
          ),
  );
  print("FFI bindings generated!");
}
