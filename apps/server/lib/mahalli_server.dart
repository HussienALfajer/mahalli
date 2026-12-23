/// The sync server (decision 0010): one encrypted file per shop, and a separate one for the vendor.
///
/// It orders operations and passes them on. It never reads what is inside one.
library;

export 'src/http_api.dart';
export 'src/server_storage.dart' show ServerStorage;
export 'src/shop_log.dart' show ShopLog;
export 'src/sync_service.dart';
export 'src/vendor_file.dart' show DeviceIdentity, DeviceRecord, JoinRefused, Joined, VendorFile;
