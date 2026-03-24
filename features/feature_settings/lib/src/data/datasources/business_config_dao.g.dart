// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_config_dao.dart';

// ignore_for_file: type=lint
mixin _$BusinessConfigDaoMixin on DatabaseAccessor<GeneratedDatabase> {
  $BusinessConfigsTable get businessConfigs => attachedDatabase.businessConfigs;
  BusinessConfigDaoManager get managers => BusinessConfigDaoManager(this);
}

class BusinessConfigDaoManager {
  final _$BusinessConfigDaoMixin _db;
  BusinessConfigDaoManager(this._db);
  $$BusinessConfigsTableTableManager get businessConfigs =>
      $$BusinessConfigsTableTableManager(
        _db.attachedDatabase,
        _db.businessConfigs,
      );
}
