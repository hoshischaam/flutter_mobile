// ...existing code...
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:developer' as developer;
import '../models/midtrans_payment_model.dart';

class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  static PersistCookieJar? _cookieJar;

  // Base URL backend lokal (Docker) - port 3000
  // Gunakan IP Mac 192.168.1.90 untuk akses dari emulator/device
  static const String _baseUrl = 'http://192.168.1.90:3000/api/v1';

  // Constructor privat
  ApiService._(this._dio, this._storage) {
    // Cookie manager (jika tersedia)
    if (_cookieJar != null) {
      _dio.interceptors.add(CookieManager(_cookieJar!));
    }

    // Tambahkan interceptor otentikasi (refresh token otomatis)
    _dio.interceptors.add(_createAuthInterceptor());
  }

  // Factory create untuk inisialisasi async
  static Future<ApiService> create() async {
    final appDocsDir = await getApplicationDocumentsDirectory();
    final cookiePath = p.join(appDocsDir.path, ".cookies");
    _cookieJar = PersistCookieJar(
      ignoreExpires: true,
      storage: FileStorage(cookiePath),
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    // Tambahkan logging interceptor untuk debugging network
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        // compact: true, // <-- HAPUS jika analyzer error
        // gunakan logPrint supaya log masuk ke developer.log
        logPrint: (obj) => developer.log(obj.toString(), name: 'Dio'),
      ),
    );

    final storage = const FlutterSecureStorage();

    final apiService = ApiService._(dio, storage);

    // Muat token dari secure storage jika ada
    final token = await storage.read(key: 'accessToken');
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }

    developer.log(
      'ApiService initialized. baseUrl=$_baseUrl',
      name: 'ApiService',
    );
    return apiService;
  }

  // Getter
  Dio get dio => _dio;
  FlutterSecureStorage get storage => _storage;

  // Interceptor otentikasi + refresh
  Interceptor _createAuthInterceptor() {
    return QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final token = await _storage.read(key: 'accessToken');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        } catch (e) {
          developer.log(
            'Error reading token from storage: $e',
            name: 'ApiService',
          );
        }
        return handler.next(options);
      },
      onError: (DioException err, handler) async {
        try {
          final status = err.response?.statusCode;
          final path = err.requestOptions.path;
          if (status == 401 &&
              !path.endsWith('/auth/login') &&
              !path.endsWith('/auth/refresh')) {
            developer.log(
              '401 received for $path, attempting refresh...',
              name: 'ApiService',
            );

            final refreshResponse = await _dio.post('/auth/refresh');

            if ((refreshResponse.statusCode == 200 ||
                    refreshResponse.statusCode == 201) &&
                refreshResponse.data is Map<String, dynamic>) {
              final refreshData =
                  (refreshResponse.data as Map<String, dynamic>)['data'];
              final newAccessToken = refreshData is Map<String, dynamic>
                  ? _readString(refreshData, const [
                      'access_token',
                      'accessToken',
                      'token',
                    ])
                  : null;
              final newRefreshToken = refreshData is Map<String, dynamic>
                  ? _readString(refreshData, const [
                      'refresh_token',
                      'refreshToken',
                    ])
                  : null;

              if (newAccessToken == null) {
                developer.log(
                  'Refresh succeeded but no access token was returned.',
                  name: 'ApiService',
                );
                return handler.next(err);
              }

              await _storage.write(key: 'accessToken', value: newAccessToken);
              if (newRefreshToken != null) {
                await _storage.write(
                  key: 'refreshToken',
                  value: newRefreshToken,
                );
              }

              _dio.options.headers['Authorization'] = 'Bearer $newAccessToken';
              err.requestOptions.headers['Authorization'] =
                  'Bearer $newAccessToken';

              developer.log(
                'Refresh success, retrying original request: $path',
                name: 'ApiService',
              );

              final retryResponse = await _dio.fetch(err.requestOptions);
              return handler.resolve(retryResponse);
            } else {
              developer.log(
                'Refresh returned unexpected response: ${refreshResponse.data}',
                name: 'ApiService',
              );
            }
          }
        } catch (refreshErr) {
          developer.log('Refresh failed: $refreshErr', name: 'ApiService');
          await _storage.deleteAll();
          if (_cookieJar != null) await _cookieJar!.deleteAll();
        }
        return handler.next(err);
      },
    );
  }

  // OTENTIKASI ---------------------------------------------------------------
  Future<void> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      developer.log(
        'login response: ${response.statusCode} ${response.data}',
        name: 'ApiService',
      );

      final statusCode = response.statusCode ?? 0;
      final body = response.data;

      if ((statusCode == 200 || statusCode == 201) &&
          body is Map<String, dynamic>) {
        final rawData = body['data'];
        final data = rawData is Map<String, dynamic>
            ? rawData
            : <String, dynamic>{};

        final accessToken = _readString(data, const [
          'access_token',
          'accessToken',
          'token',
        ]);

        final refreshToken = _readString(data, const [
          'refresh_token',
          'refreshToken',
        ]);

        final userId = _extractUserId(data) ?? '';

        if (accessToken != null) {
          await _storage.write(key: 'accessToken', value: accessToken);
          _dio.options.headers['Authorization'] = 'Bearer $accessToken';
        } else {
          developer.log(
            'Login response does not include an access token; assuming cookie/session auth.',
            name: 'ApiService',
          );
        }

        if (refreshToken != null) {
          await _storage.write(key: 'refreshToken', value: refreshToken);
        }

        if (userId.isNotEmpty) {
          await _storage.write(key: 'userId', value: userId);
        }

        developer.log(
          'Login successful: userId=${userId.isEmpty ? 'unknown' : userId}',
          name: 'ApiService',
        );
      } else {
        final msg = body is Map<String, dynamic> && body['message'] != null
            ? body['message'].toString()
            : 'Login gagal';
        throw Exception(msg);
      }
    } on DioException catch (e) {
      developer.log('DioException in login: ${e.message}', name: 'ApiService');
      rethrow;
    } catch (e) {
      developer.log('Exception in login: $e', name: 'ApiService');
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {'name': name, 'email': email, 'password': password},
      );

      developer.log(
        'register response: ${response.statusCode} ${response.data}',
        name: 'ApiService',
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final msg = response.data != null && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Register gagal';
        throw Exception(msg);
      }
    } on DioException catch (e) {
      developer.log(
        'DioException in register: ${e.message}',
        name: 'ApiService',
      );
      rethrow;
    } catch (e) {
      developer.log('Exception in register: $e', name: 'ApiService');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
      developer.log(
        'forgotPassword response: ${response.statusCode} ${response.data}',
        name: 'ApiService',
      );

      if (response.statusCode != 200) {
        final msg = response.data != null && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Request forgot password gagal';
        throw Exception(msg);
      }
      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data);
      }
      return const {};
    } on DioException catch (e) {
      developer.log(
        'DioException in forgotPassword: ${e.message}',
        name: 'ApiService',
      );
      rethrow;
    } catch (e) {
      developer.log('Exception in forgotPassword: $e', name: 'ApiService');
      rethrow;
    }
  }

  Future<void> resetPasswordWithToken({
    required String tokenId,
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/reset-password',
        data: {'tokenId': tokenId, 'token': token, 'newPassword': newPassword},
      );
      final status = response.statusCode ?? 0;
      if (status != 200) {
        final msg = response.data != null && response.data['message'] != null
            ? response.data['message'].toString()
            : 'Gagal mengatur ulang password';
        throw Exception(msg);
      }
    } on DioException catch (e) {
      final message =
          e.response?.data?['error']?['message'] ??
          e.message ??
          'Gagal mengatur ulang password';
      throw Exception(message);
    }
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/reset-password',
        data: {'oldPassword': oldPassword, 'newPassword': newPassword},
      );
      final status = response.statusCode ?? 0;
      if (status != 200) {
        throw Exception('Gagal mengubah password');
      }
    } on DioException catch (e) {
      final message =
          e.response?.data?['error']?['message'] ??
          e.message ??
          'Gagal mengubah password';
      throw Exception(message);
    }
  }

  Future<void> logout() async {
    try {
      try {
        await _dio.post('/auth/logout');
      } catch (_) {}
    } finally {
      await _storage.deleteAll();
      if (_cookieJar != null) await _cookieJar!.deleteAll();
      _dio.options.headers.remove('Authorization');
      developer.log(
        'Logged out, cleared storage and cookies',
        name: 'ApiService',
      );
    }
  }

  Future<MidtransWithdrawResult> withdrawWallet({
    required String userId,
    required double amount,
    required String balanceType,
    required String bankCode,
    required String accountNumber,
    required String accountHolderName,
    String? legacyBalanceType,
    List<String> balanceTypeAliases = const [],
    List<String> legacyBalanceTypeAliases = const [],
    String? email,
    String? phone,
    String? notes,
  }) async {
    final payload = <String, dynamic>{
      'user_id': userId,
      'userId': userId,
      'uid': userId,
      'amount': amount,
      'nominal': amount,
      'value': amount,
      'jumlah': amount,
      'balance_type': balanceType,
      'balanceType': balanceType,
      'saldo_type': balanceType,
      'saldoType': balanceType,
      'wallet_type': balanceType,
      'walletType': balanceType,
      'source': balanceType,
      'source_alias': balanceType,
      'balanceTypeAlias': balanceType,
      'balance_type_alias': balanceType,
    };

    if (legacyBalanceType != null && legacyBalanceType.isNotEmpty) {
      payload.addAll({
        'legacy_balance_type': legacyBalanceType,
        'legacyBalanceType': legacyBalanceType,
        'legacySource': legacyBalanceType,
        'saldo_type_legacy': legacyBalanceType,
        'saldoTypeLegacy': legacyBalanceType,
        'wallet_type_legacy': legacyBalanceType,
        'walletTypeLegacy': legacyBalanceType,
        'source': legacyBalanceType,
      });
    }

    if (balanceTypeAliases.isNotEmpty) {
      payload['balanceTypeAliases'] = balanceTypeAliases;
    }
    if (legacyBalanceTypeAliases.isNotEmpty) {
      payload['legacyBalanceTypeAliases'] = legacyBalanceTypeAliases;
    }

    payload.addAll({
      'bank_code': bankCode,
      'bankCode': bankCode,
      'bank': bankCode,
      'account_number': accountNumber,
      'accountNumber': accountNumber,
      'account_holder_name': accountHolderName,
      'accountHolderName': accountHolderName,
      'beneficiary_name': accountHolderName,
      'beneficiary_account': accountNumber,
      'beneficiary_bank': bankCode,
    });

    if (email != null && email.isNotEmpty) {
      payload.addAll({'email': email, 'beneficiary_email': email});
    }
    if (phone != null && phone.isNotEmpty) {
      payload.addAll({'phone': phone, 'beneficiary_phone': phone});
    }
    if (notes != null && notes.trim().isNotEmpty) {
      payload.addAll({'notes': notes.trim(), 'description': notes.trim()});
    }

    final rawResponse = await _postForData(
      endpoints: const [
        '/wallet/withdraw',
        '/wallet/tarik-saldo',
        '/wallet/withdrawal',
        '/saldo/withdraw',
        '/tarik-saldo',
      ],
      payload: payload,
      contextLabel: 'withdrawWallet',
    );

    final mapped =
        _extractDataMap(rawResponse) ??
        (rawResponse is Map<String, dynamic>
            ? rawResponse
            : <String, dynamic>{});
    mapped['user_id'] ??= userId;
    mapped['amount'] ??= amount;
    mapped['status'] ??= 'PENDING';
    return MidtransWithdrawResult.fromMap(mapped);
  }

  Future<MidtransTopupIntent> topupWallet({
    required String userId,
    required double amount,
    String channel = 'manual',
    String? note,
    String? bankCode,
    String? bankName,
    String? accountNumber,
    String? accountHolderName,
  }) async {
    final payload = <String, dynamic>{
      'user_id': userId,
      'userId': userId,
      'uid': userId,
      'amount': amount,
      'nominal': amount,
      'value': amount,
      'jumlah': amount,
      'channel': channel,
      'payment_method': channel,
      'method': channel,
    };

    if (note != null && note.trim().isNotEmpty) {
      payload.addAll({'description': note, 'note': note, 'keterangan': note});
    }

    if (bankCode != null && bankCode.isNotEmpty) {
      payload.addAll({
        'bank_code': bankCode,
        'bankCode': bankCode,
        'preferred_bank': bankCode,
      });
    }

    if (bankName != null && bankName.isNotEmpty) {
      payload.addAll({'bank_name': bankName, 'bankName': bankName});
    }

    if (accountNumber != null && accountNumber.isNotEmpty) {
      payload.addAll({
        'account_number': accountNumber,
        'accountNumber': accountNumber,
      });
    }

    if (accountHolderName != null && accountHolderName.isNotEmpty) {
      payload.addAll({
        'account_holder_name': accountHolderName,
        'accountHolderName': accountHolderName,
        'customer_name': accountHolderName,
      });
    }

    final rawResponse = await _postForData(
      endpoints: const [
        '/wallet/topup',
        '/wallet/deposit',
        '/wallet/top-up',
        '/saldo/topup',
        '/topup',
      ],
      payload: payload,
      contextLabel: 'topupWallet',
    );

    final mapped =
        _extractDataMap(rawResponse) ??
        (rawResponse is Map<String, dynamic>
            ? rawResponse
            : <String, dynamic>{});
    mapped['order_id'] ??= payload['order_id'] ?? '';
    mapped['user_id'] ??= userId;
    mapped['gross_amount'] ??= amount;

    if (mapped['redirect_url'] == null && rawResponse is Map<String, dynamic>) {
      for (final entry in rawResponse.entries) {
        if (entry.value is Map<String, dynamic>) {
          final nested = entry.value as Map<String, dynamic>;
          if (nested.containsKey('redirect_url')) {
            mapped['redirect_url'] = nested['redirect_url'];
          }
        }
      }
    }

    if ((mapped['redirect_url'] == null ||
            (mapped['redirect_url'] as String?)?.isEmpty == true) &&
        mapped['snap_token'] != null) {
      final snapToken = mapped['snap_token'].toString();
      mapped['redirect_url'] =
          'https://app.sandbox.midtrans.com/snap/v3/redirection/$snapToken';
    }

    final intent = MidtransTopupIntent.fromMap(mapped);
    if (intent.orderId.isEmpty || intent.redirectUrl.isEmpty) {
      throw Exception('Respons top up Midtrans tidak valid.');
    }
    return intent;
  }

  Future<MidtransPaymentStatus> getPaymentStatus(String orderId) async {
    final endpoints = <String>[
      '/payment/status/$orderId',
      '/wallet/payment-status/$orderId',
      '/wallet/payment/$orderId',
    ];

    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);
        final statusCode = response.statusCode ?? 0;
        if (statusCode == 200 || statusCode == 201) {
          final mapped =
              _extractDataMap(response.data) ??
              (response.data is Map<String, dynamic>
                  ? response.data as Map<String, dynamic>
                  : <String, dynamic>{});
          mapped['order_id'] ??= orderId;
          return MidtransPaymentStatus.fromMap(mapped);
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'getPaymentStatus failed on $endpoint: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }

    throw Exception('Status pembayaran tidak ditemukan.');
  }

  Future<List<Map<String, dynamic>>> getWalletTransactions(
    String userId,
  ) async {
    final endpoints = <String>[
      '/wallet/transactions/$userId',
      '/wallet-transactions/$userId',
      '/wallet/transactions?user_id=$userId',
      '/wallet-transactions?user_id=$userId',
      '/transactions/wallet/$userId',
      '/riwayat-saldo/$userId',
    ];

    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);
        final statusCode = response.statusCode ?? 0;
        if (statusCode == 200 || statusCode == 201) {
          final list = _extractDataList(response.data);
          if (list != null) {
            return list.whereType<Map<String, dynamic>>().toList(
              growable: false,
            );
          }
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'Wallet transactions request to $endpoint failed: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getAvailableVouchers({
    required String userId,
    int limit = 50,
  }) async {
    final endpoints = <String>[
      '/wallet/vouchers/$userId?limit=$limit',
      '/vouchers/$userId?limit=$limit',
      '/wallet/vouchers?user_id=$userId&limit=$limit',
    ];

    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);
        final statusCode = response.statusCode ?? 0;
        if (statusCode == 200 || statusCode == 201) {
          final list = _extractDataList(response.data);
          if (list != null) {
            return list.whereType<Map<String, dynamic>>().toList(
              growable: false,
            );
          }
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'Available vouchers request to $endpoint failed: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    return [];
  }

  String? _readString(Map<String, dynamic> source, List<String> keys) {
    for (final key in keys) {
      if (!source.containsKey(key)) continue;
      final value = source[key];
      final normalized = _normalizeToString(value);
      if (normalized != null) {
        return normalized;
      }
    }
    return null;
  }

  String? _extractUserId(Map<String, dynamic> data) {
    final directId = _readString(data, const [
      'user_id',
      'userId',
      'id',
      'Id',
      'ID',
      'uid',
    ]);
    if (directId != null) {
      return directId;
    }

    final user = data['user'];
    if (user is Map<String, dynamic>) {
      return _readString(user, const ['id', 'user_id', 'userId']);
    }
    return null;
  }

  String? _normalizeToString(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (value is num) {
      return value.toString();
    }
    return null;
  }

  Future<String?> resolveUserId() async {
    final stored = await _storage.read(key: 'userId');
    if (stored != null && stored.isNotEmpty) {
      return stored;
    }

    final fallbackEndpoints = <String>[
      '/auth/me',
      '/users/me',
      '/auth/profile',
    ];

    for (final endpoint in fallbackEndpoints) {
      try {
        final response = await _dio.get(endpoint);
        if (response.statusCode != 200 && response.statusCode != 201) {
          continue;
        }
        final dataMap = _extractDataMap(response.data);
        if (dataMap == null) {
          continue;
        }
        final id = _extractUserId(dataMap);
        if (id != null && id.isNotEmpty) {
          await _storage.write(key: 'userId', value: id);
          return id;
        }
      } on DioException catch (e) {
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'Failed to resolve userId via $endpoint: ${e.message}',
          name: 'ApiService',
        );
      } catch (e) {
        developer.log(
          'Unexpected error resolving userId via $endpoint: $e',
          name: 'ApiService',
        );
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> getWalletSummary(String userId) async {
    final endpoints = <String>[
      '/saldo/$userId',
      '/wallet-summary/$userId',
      '/wallet/summary/$userId',
      '/wallet-summary?user_id=$userId',
      '/wallet/summary?user_id=$userId',
    ];

    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);
        final statusCode = response.statusCode ?? 0;
        if (statusCode == 200 || statusCode == 201) {
          final dataMap = _extractDataMap(response.data);
          if (dataMap != null && dataMap.isNotEmpty) {
            return dataMap;
          }
        }
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'Wallet summary request to $endpoint failed: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    return null;
  }

  Future<Map<String, dynamic>?> claimVoucher({
    required String voucherCode,
    String? userId,
  }) async {
    final payload = <String, dynamic>{
      'kode_voucher': voucherCode,
      'kodeVoucher': voucherCode,
      'voucher_code': voucherCode,
      'voucherCode': voucherCode,
      'code': voucherCode,
    };

    if (userId != null && userId.isNotEmpty) {
      payload.addAll({'user_id': userId, 'userId': userId, 'uid': userId});
    }

    final endpoints = <String>[
      '/klaim-voucher',
      '/voucher/claim',
      '/wallet/voucher/claim',
    ];

    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.post(endpoint, data: payload);
        final status = response.statusCode ?? 0;
        if (status == 200 || status == 201) {
          return _extractDataMap(response.data);
        }
        developer.log(
          'claimVoucher unexpected status $status on $endpoint',
          name: 'ApiService',
        );
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          'claimVoucher failed on $endpoint: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }

    throw Exception('Endpoint klaim voucher tidak ditemukan di backend.');
  }

  Future<dynamic> _postForData({
    required List<String> endpoints,
    required Map<String, dynamic> payload,
    required String contextLabel,
  }) async {
    DioException? lastError;

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.post(endpoint, data: payload);
        final statusCode = response.statusCode ?? 0;
        if (statusCode == 200 ||
            statusCode == 201 ||
            statusCode == 202 ||
            statusCode == 204) {
          return response.data;
        }
        developer.log(
          '$contextLabel unexpected status $statusCode for $endpoint',
          name: 'ApiService',
        );
      } on DioException catch (e) {
        lastError = e;
        final status = e.response?.statusCode ?? 0;
        if (status == 404) {
          continue;
        }
        developer.log(
          '$contextLabel failed for $endpoint: ${e.message}',
          name: 'ApiService',
        );
      }
    }

    if (lastError != null) {
      throw lastError;
    }

    throw Exception(
      '$contextLabel tidak menemukan endpoint yang valid atau tidak mengembalikan data.',
    );
  }

  Map<String, dynamic>? _extractDataMap(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      final lowered = <String, dynamic>{
        for (final entry in payload.entries)
          entry.key.toString().toLowerCase(): entry.value,
      };

      const candidateKeys = [
        'data',
        'wallet',
        'wallet_summary',
        'walletsummary',
        'walletdata',
        'saldo',
        'result',
      ];

      for (final key in candidateKeys) {
        if (lowered.containsKey(key)) {
          final nested = lowered[key];
          final nestedMap = _extractDataMap(nested);
          if (nestedMap != null) {
            return nestedMap;
          }
        }
      }
      return payload;
    }

    if (payload is List && payload.isNotEmpty) {
      return _extractDataMap(payload.first);
    }

    return null;
  }

  List<dynamic>? _extractDataList(dynamic payload) {
    if (payload is List) {
      return payload;
    }

    if (payload is Map<String, dynamic>) {
      final lowered = <String, dynamic>{
        for (final entry in payload.entries)
          entry.key.toString().toLowerCase(): entry.value,
      };

      const candidateKeys = [
        'data',
        'items',
        'transactions',
        'wallet_transactions',
        'riwayat',
        'history',
        'records',
        'results',
        'list',
      ];

      for (final key in candidateKeys) {
        if (!lowered.containsKey(key)) continue;
        final nested = lowered[key];
        final nestedList = _extractDataList(nested);
        if (nestedList != null) {
          return nestedList;
        }
      }
    }

    return null;
  }
}
