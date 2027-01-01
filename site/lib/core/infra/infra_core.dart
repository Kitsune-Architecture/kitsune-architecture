/// Barrel of the `infra/` container. It gathers the two environments, and compiles in both: what reads the
/// disk imports it with `@Import` (the Jaspr tutorial, *The two
/// environments*).
library;

export 'console/console_infra.dart';
export 'files/files_infra.dart';
export 'http/http_infra.dart';
export 'storage/storage_infra.dart';
