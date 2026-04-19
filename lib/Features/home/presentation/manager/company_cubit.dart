import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:sales_rep2/Features/Order/data/models/brand_model.dart';
import 'package:sales_rep2/Features/home/data/models/filter_company_model.dart';
import 'package:sales_rep2/core/services/local_notification_service.dart';
import 'package:sales_rep2/core/utils/cache_helper.dart';

import '../../data/repos/repos_company/company_repo.dart';
import 'company_state.dart';

class HomeCompanyCubit extends Cubit<HomeCompanyState> {
  final HomeCompanyRepository repository;

  static const String _permanentAddedIdsKey = 'permanent_manually_added_ids';
  List<CompanyVisit> _companies = [];

  HomeCompanyCubit({required this.repository}) : super(HomeCompanyInitial());

  // 🔹 مزامنة شاملة وانتظارها (تستخدم عند أول دخول أو تحديث يدوي)
  Future<void> syncAllDataFirstTime() async {
    emit(HomeCompanyLoading()); // نغير الحالة لإظهار مؤشر التحميل
    try {
      await repository.refreshAllData(); 
      await fetchCompanies(forceRefresh: true);
    } catch (e) {
      if (kDebugMode) print('CRITICAL SYNC ERROR: $e');
      await fetchCompanies(); // محاولة جلب ما هو متاح
    }
  }

  Future<void> checkForUpdates() async {
    try {
      final String serverTimeStr = await repository.checkProductUpdate();
      if (serverTimeStr.isEmpty) return;

      final String? lastLocalSync = CacheHelper.getData('last_sync_time');

      if (lastLocalSync != null && lastLocalSync.isNotEmpty) {
        String cleanServerTime = serverTimeStr.trim().replaceAll(' ', 'T');
        String cleanLocalTime = lastLocalSync.trim().split('.').first.replaceAll(' ', 'T');

        try {
          DateTime serverDate = DateTime.parse(cleanServerTime);
          DateTime localDate = DateTime.parse(cleanLocalTime);

          if (serverDate.isAfter(localDate)) {
            LocalNotificationService.showNotification(
              title: "شركاء",
              body: "تم إضافة منتجات جديدة يرجى تحديث البيانات",
              payload: "refresh_data", 
            );
          }
        } catch (e) {
          await CacheHelper.saveData(key: 'last_sync_time', value: serverTimeStr);
        }
      } else {
        await CacheHelper.saveData(key: 'last_sync_time', value: serverTimeStr);
      }
    } catch (e) {
    }
  }

  Future<void> refreshData() async {
    emit(HomeCompanyLoading());
    try {
      await _clearManualAdditions();
      await _clearAllDailyStates();
      
      await repository.refreshAllData();
      await fetchCompanies(forceRefresh: true);
      
      emit(HomeRefreshSuccess());
    } catch (e) {
      await fetchCompanies();
      emit(HomeCompanyError("فشل التحديث: $e"));
      await Future.delayed(const Duration(seconds: 2));
      emit(HomeCompanyLoaded(List.from(_companies), updateTime: DateTime.now()));
    }
  }

  Future<void> _clearManualAdditions() async {
    final String? addedIdsRaw = CacheHelper.getData(_permanentAddedIdsKey);
    if (addedIdsRaw != null) {
      List<dynamic> addedIds = jsonDecode(addedIdsRaw);
      for (var id in addedIds) {
        await CacheHelper.removeData('company_full_permanent_$id');
      }
      await CacheHelper.removeData(_permanentAddedIdsKey);
    }
  }

  Future<void> _clearAllDailyStates() async {
    final allKeys = CacheHelper.getAllKeys();
    for (var key in allKeys) {
      if (key.startsWith('company_daily_')) {
        await CacheHelper.removeData(key);
      }
    }
  }

  Future<void> fetchCompanies({bool forceRefresh = false}) async {
    final Box<CompanyVisit> visitsBox = Hive.box<CompanyVisit>('visitsBox');

    if (_companies.isEmpty && visitsBox.isNotEmpty) {
      _companies = visitsBox.values.toList();
      await _restoreCompaniesState();
      emit(HomeCompanyLoaded(List.from(_companies), updateTime: DateTime.now()));
    }

    if (_companies.isEmpty) emit(HomeCompanyLoading());

    try {
      final remoteCompanies = await repository.fetchCompanies();
      _companies = List<CompanyVisit>.from(remoteCompanies);
      
      await visitsBox.clear();
      await visitsBox.addAll(_companies);
    } catch (e) {
      if (kDebugMode) print('CUBIT ERROR in fetchCompanies: $e');
    }

    final String? addedIdsRaw = CacheHelper.getData(_permanentAddedIdsKey);
    List<dynamic> addedIds = addedIdsRaw != null ? jsonDecode(addedIdsRaw) : [];

    for (var id in addedIds) {
      final permanentKey = 'company_full_permanent_$id';
      final cachedData = CacheHelper.getData(permanentKey);
      if (cachedData != null) {
        final CompanyVisit cachedCustomer = CompanyVisit.fromCacheJson(jsonDecode(cachedData));
        if (!_companies.any((c) => c.id == cachedCustomer.id && c.day == cachedCustomer.day)) {
          _companies.add(cachedCustomer);
        }
      }
    }

    await _restoreCompaniesState();
    
    final seen = <String>{};
    _companies.retainWhere((c) => seen.add('${c.id}_${c.day}'));
    _companies.sort((a, b) => a.sort.compareTo(b.sort));

    emit(HomeCompanyLoaded(List<CompanyVisit>.from(_companies), updateTime: DateTime.now()));
    checkForUpdates();
  }

  void addVisit(CompanyVisit visit) async {
    int currentDay = DateTime.now().weekday;
    int myDaySystem = (currentDay == 7) ? 0 : currentDay;
    final updatedVisit = visit.copyWith(day: myDaySystem, visited: true, actionTaken: true);

    if (!_companies.any((c) => c.id == updatedVisit.id && c.day == myDaySystem)) {
      _companies.add(updatedVisit);
    }

    final permanentKey = 'company_full_permanent_${updatedVisit.id}';
    await CacheHelper.saveData(key: permanentKey, value: jsonEncode(updatedVisit.toJson()));

    final String? currentIdsRaw = CacheHelper.getData(_permanentAddedIdsKey);
    List<dynamic> currentIds = currentIdsRaw != null ? jsonDecode(currentIdsRaw) : [];
    if (!currentIds.contains(updatedVisit.id)) {
      currentIds.add(updatedVisit.id);
      await CacheHelper.saveData(key: _permanentAddedIdsKey, value: jsonEncode(currentIds));
    }

    await _saveDailyState(updatedVisit);
    emit(HomeCompanyLoaded(List<CompanyVisit>.from(_companies), updateTime: DateTime.now()));
  }

  void updateVisitState(int companyId, {bool? visited, bool? bought, bool? actionTaken}) async {
    final index = _companies.indexWhere((c) => c.id == companyId);
    if (index != -1) {
      _companies[index] = _companies[index].copyWith(
        visited: visited ?? _companies[index].visited,
        bought: bought ?? _companies[index].bought,
        actionTaken: actionTaken ?? _companies[index].actionTaken,
      );
      await _saveDailyState(_companies[index]);
      emit(HomeCompanyLoaded(List<CompanyVisit>.from(_companies), updateTime: DateTime.now()));
    }
  }

  Future<void> _saveDailyState(CompanyVisit company) async {
    final today = DateTime.now().toString().split(' ').first;
    final dailyKey = 'company_daily_${company.id}_${company.day}';
    await CacheHelper.saveData(
      key: dailyKey,
      value: jsonEncode({
        'visited': company.visited,
        'bought': company.bought,
        'actionTaken': company.actionTaken,
        'date': today,
      }),
    );
  }

  Future<void> _restoreCompaniesState() async {
    final today = DateTime.now().toString().split(' ').first;
    for (var i = 0; i < _companies.length; i++) {
      final company = _companies[i];
      final dailyKey = 'company_daily_${company.id}_${company.day}';
      final dailyDataRaw = CacheHelper.getData(dailyKey);

      if (dailyDataRaw != null) {
        final data = jsonDecode(dailyDataRaw);
        if (data['date'] == today) {
          _companies[i] = _companies[i].copyWith(
            visited: data['visited'] ?? false,
            bought: data['bought'] ?? false,
            actionTaken: data['actionTaken'] ?? false,
          );
        }
      }
    }
  }

  List<CompanyVisit> get allCompanies => List<CompanyVisit>.from(_companies);
}
