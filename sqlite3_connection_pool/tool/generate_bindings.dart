import 'package:ffigen/ffigen.dart';
import 'package:logging/logging.dart';

void main() {
  Logger.root.onRecord.listen(print);

  final generator = FfiGenerator(
    output: Output(
      dartFile: Uri.parse('lib/src/ffi.g.dart'),
      preamble: '// ignore_for_file: type=lint',
      style: NativeExternalBindings(
        assetId: 'package:sqlite3_connection_pool/sqlite3_connection_pool.dart',
      ),
    ),
    headers: Headers(entryPoints: [Uri.parse('src/headers.h')]),
    functions: Functions(
      include: (node) =>
          node.originalName.startsWith('pkg_sqlite3_connection_pool'),
      // These functions post completions to a port without obtaining locks.
      isLeaf: (node) =>
          node.originalName.contains('obtain') ||
          node.originalName.contains('stmt_cache'),
      // Close functions are used for native finalizers.
      includeSymbolAddress: (node) => node.originalName.contains('close'),
    ),
    structs: Structs(
      include: (node) =>
          node.originalName == 'InitializedPool' ||
          node.originalName == 'PoolConnection',
    ),
  );
  generator.generate();
}
