import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/core/network/dio_client.dart';
import 'package:yathra_care/features/wishlist/data/models/favorite_item_model.dart';
import 'package:yathra_care/features/wishlist/data/models/wishlist_item_model.dart';
import 'package:yathra_care/features/wishlist/data/wishlist_repository.dart';
import 'package:yathra_care/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:yathra_care/features/wishlist/presentation/widgets/wishlist_card_widget.dart';
import 'package:yathra_care/features/wishlist/providers/wishlist_providers.dart';

class MockWishlistNotifier extends WishlistNotifier {
  MockWishlistNotifier(
    super.repository,
    super.ref, [
    List<WishlistItemModel> initial = const [],
  ]) {
    state = initial;
  }

  @override
  Future<void> fetchFavorites() async {
    // Controlled in widget tests
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await AuthSession.instance.saveToken('test_sanctum_bearer_token');
  });

  const sampleFavoritesResponseJson = {
    "success": true,
    "data": [
      {
        "id": 4,
        "branch_id": "branch_1793776544_352",
        "category_id": "workshop",
        "branch_name": "ABC Motors tty",
        "address": "123, MG Road, Kochi, Kerala- 682016",
        "photo": "https://relaxplzz.com/yatracare/storage/provider_photos/main/abc_front.jpg"
      },
      {
        "id": 5,
        "branch_id": "branch_9876543210_101",
        "category_id": "fuel",
        "branch_name": "Indian Oil Station",
        "address": "NH 66, Aluva, Kerala",
        "photo": null
      }
    ]
  };

  group('Favorites API Model Parsing Tests', () {
    test('parses UserFavoritesResponse with list of FavoriteItemModel', () {
      final response = UserFavoritesResponse.fromJson(sampleFavoritesResponseJson);

      expect(response.success, isTrue);
      expect(response.data.length, equals(2));

      final item1 = response.data[0];
      expect(item1.id, equals(4));
      expect(item1.branchId, equals('branch_1793776544_352'));
      expect(item1.categoryId, equals('workshop'));
      expect(item1.branchName, equals('ABC Motors tty'));
      expect(item1.address, equals('123, MG Road, Kochi, Kerala- 682016'));
      expect(item1.photo, equals('https://relaxplzz.com/yatracare/storage/provider_photos/main/abc_front.jpg'));

      final item2 = response.data[1];
      expect(item2.id, equals(5));
      expect(item2.branchId, equals('branch_9876543210_101'));
      expect(item2.categoryId, equals('fuel'));
      expect(item2.branchName, equals('Indian Oil Station'));
      expect(item2.photo, isNull);
    });

    test('parses ToggleFavoriteResponse for bookmarking and unbookmarking', () {
      final addJson = {
        "success": true,
        "is_favorite": true,
        "message": "Added to favorites"
      };
      final addRes = ToggleFavoriteResponse.fromJson(addJson);
      expect(addRes.success, isTrue);
      expect(addRes.isFavorite, isTrue);
      expect(addRes.message, equals('Added to favorites'));

      final removeJson = {
        "success": true,
        "is_favorite": false,
        "message": "Removed from favorites"
      };
      final removeRes = ToggleFavoriteResponse.fromJson(removeJson);
      expect(removeRes.success, isTrue);
      expect(removeRes.isFavorite, isFalse);
      expect(removeRes.message, equals('Removed from favorites'));
    });

    test('ToggleFavoriteRequest produces expected JSON payload', () {
      const req = ToggleFavoriteRequest(
        branchId: 'branch_1793776544_352',
        categoryId: 'workshop',
      );
      final json = req.toJson();
      expect(json['branch_id'], equals('branch_1793776544_352'));
      expect(json['category_id'], equals('workshop'));
    });

    test('WishlistItemModel.fromFavorite correctly maps API model and preserves mock images', () {
      const fav = FavoriteItemModel(
        id: 10,
        branchId: 'branch_123',
        categoryId: 'workshop',
        branchName: 'Kochi Auto Works',
        address: 'Palarivattom, Kochi',
        photo: null,
      );

      final item = WishlistItemModel.fromFavorite(fav);
      expect(item.id, equals('branch_123'));
      expect(item.name, equals('Kochi Auto Works'));
      expect(item.categoryKey, equals('workshop'));
      expect(item.categoryName, equals('Workshops'));
      expect(item.locationText, equals('Palarivattom, Kochi'));
      expect(item.isFavorite, isTrue);
      // Preserves existing local mock asset when API photo is null
      expect(item.imagePath, isNotEmpty);
      expect(item.imagePath.startsWith('assets/'), isTrue);
    });
  });

  group('WishlistRepository API Integration Tests', () {
    test('fetchUserFavorites sends GET /user/favorites', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      String? capturedMethod;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedMethod = options.method;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleFavoritesResponseJson,
              ),
            );
          },
        ),
      );

      final repo = WishlistRepository(dioClient: dioClient);
      final response = await repo.fetchUserFavorites();

      expect(capturedPath, equals('/user/favorites'));
      expect(capturedMethod, equals('GET'));
      expect(response.success, isTrue);
      expect(response.data.length, equals(2));
      expect(response.data.first.branchId, equals('branch_1793776544_352'));
    });

    test('toggleFavorite sends POST /user/favorites/toggle with branch_id and category_id', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      String? capturedPath;
      String? capturedMethod;
      dynamic capturedData;

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedPath = options.path;
            capturedMethod = options.method;
            capturedData = options.data;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  "success": true,
                  "is_favorite": true,
                  "message": "Added to favorites"
                },
              ),
            );
          },
        ),
      );

      final repo = WishlistRepository(dioClient: dioClient);
      final response = await repo.toggleFavorite(
        branchId: 'branch_1793776544_352',
        categoryId: 'workshop',
      );

      expect(capturedPath, equals('/user/favorites/toggle'));
      expect(capturedMethod, equals('POST'));
      expect(capturedData['branch_id'], equals('branch_1793776544_352'));
      expect(capturedData['category_id'], equals('workshop'));
      expect(response.success, isTrue);
      expect(response.isFavorite, isTrue);
    });

    test('toggleFavorite handles network / 500 error gracefully', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 500,
                  data: {"message": "Internal Server Error"},
                ),
              ),
            );
          },
        ),
      );

      final repo = WishlistRepository(dioClient: dioClient);
      final response = await repo.toggleFavorite(
        branchId: 'branch_err',
        categoryId: 'workshop',
      );

      expect(response.success, isFalse);
      expect(response.message, contains('Internal Server Error'));
    });
  });

  group('WishlistNotifier & Riverpod State Management Tests', () {
    test('fetchFavorites updates state, loading, and error providers', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: sampleFavoritesResponseJson,
              ),
            );
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          wishlistRepositoryProvider.overrideWithValue(
            WishlistRepository(dioClient: dioClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(wishlistProvider.notifier);
      await notifier.fetchFavorites();

      final state = container.read(wishlistProvider);
      expect(state.length, equals(2));
      expect(state[0].id, equals('branch_1793776544_352'));
      expect(state[1].id, equals('branch_9876543210_101'));
      expect(container.read(wishlistLoadingProvider), isFalse);
      expect(container.read(wishlistErrorProvider), isNull);

      // Verify isFavorite helper
      expect(notifier.isFavorite('branch_1793776544_352'), isTrue);
      expect(notifier.isFavorite('branch_9876543210_101'), isTrue);
      expect(notifier.isFavorite('non_existent_branch'), isFalse);
    });

    test('toggleBranchFavorite performs optimistic update and retains state on success', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/user/favorites/toggle')) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "is_favorite": true,
                    "message": "Added to favorites"
                  },
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {"success": true, "data": []},
                ),
              );
            }
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          wishlistRepositoryProvider.overrideWithValue(
            WishlistRepository(dioClient: dioClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(wishlistProvider.notifier);
      // Wait for initial fetch
      await pumpEventQueue();

      final result = await notifier.toggleBranchFavorite(
        branchId: 'new_branch_555',
        categoryId: 'workshop',
      );

      expect(result, isTrue);
      expect(notifier.isFavorite('new_branch_555'), isTrue);
      expect(container.read(isBranchFavoriteProvider('new_branch_555')), isTrue);
    });

    test('toggleBranchFavorite rolls back optimistic update when API fails', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/user/favorites/toggle')) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  error: 'Connection timed out',
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {"success": true, "data": []},
                ),
              );
            }
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          wishlistRepositoryProvider.overrideWithValue(
            WishlistRepository(dioClient: dioClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(wishlistProvider.notifier);
      await pumpEventQueue();

      expect(notifier.isFavorite('failing_branch_123'), isFalse);

      final result = await notifier.toggleBranchFavorite(
        branchId: 'failing_branch_123',
        categoryId: 'workshop',
      );

      // Reverts back to false on failure!
      expect(result, isFalse);
      expect(notifier.isFavorite('failing_branch_123'), isFalse);
      expect(container.read(wishlistProvider).any((i) => i.id == 'failing_branch_123'), isFalse);
    });

    test('prevents duplicate concurrent toggle requests for the same branch', () async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      int apiCallCount = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            if (options.path.contains('/user/favorites/toggle')) {
              apiCallCount++;
              // Simulate slight network delay
              await Future.delayed(const Duration(milliseconds: 50));
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "is_favorite": true,
                    "message": "Added to favorites"
                  },
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {"success": true, "data": []},
                ),
              );
            }
          },
        ),
      );

      final container = ProviderContainer(
        overrides: [
          wishlistRepositoryProvider.overrideWithValue(
            WishlistRepository(dioClient: dioClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(wishlistProvider.notifier);

      // Trigger two concurrent toggles for the identical branch ID
      final future1 = notifier.toggleBranchFavorite(
        branchId: 'rapid_branch_999',
        categoryId: 'workshop',
      );
      final future2 = notifier.toggleBranchFavorite(
        branchId: 'rapid_branch_999',
        categoryId: 'workshop',
      );

      await Future.wait([future1, future2]);

      // Exactly 1 network request made, duplicate ignored!
      expect(apiCallCount, equals(1));
    });
  });

  group('WishlistScreen Widget Tests', () {
    testWidgets('shows loading indicator when favorites are fetching', (tester) async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wishlistRepositoryProvider.overrideWithValue(
              WishlistRepository(dioClient: dioClient),
            ),
            wishlistLoadingProvider.overrideWith((ref) => true),
            wishlistProvider.overrideWith(
              (ref) => MockWishlistNotifier(
                WishlistRepository(dioClient: dioClient),
                ref,
                [],
              ),
            ),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error state with retry button on network error', (tester) async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wishlistRepositoryProvider.overrideWithValue(
              WishlistRepository(dioClient: dioClient),
            ),
            wishlistLoadingProvider.overrideWith((ref) => false),
            wishlistErrorProvider.overrideWith((ref) => 'Network connection failed'),
            wishlistProvider.overrideWith(
              (ref) => MockWishlistNotifier(
                WishlistRepository(dioClient: dioClient),
                ref,
                [],
              ),
            ),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Unable to Load Favorites'), findsOneWidget);
      expect(find.text('Network connection failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows empty state when no items are bookmarked', (tester) async {
      final dio = Dio();
      final dioClient = DioClient.withDio(dio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wishlistRepositoryProvider.overrideWithValue(
              WishlistRepository(dioClient: dioClient),
            ),
            wishlistLoadingProvider.overrideWith((ref) => false),
            wishlistErrorProvider.overrideWith((ref) => null),
            wishlistProvider.overrideWith(
              (ref) => MockWishlistNotifier(
                WishlistRepository(dioClient: dioClient),
                ref,
                [],
              ),
            ),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Your Wishlist is Empty'), findsOneWidget);
      expect(
        find.text('Tap the heart icon on any service card to add it to your wishlist.'),
        findsOneWidget,
      );
    });

    testWidgets('renders favorite items grouped by category and toggles favorite', (tester) async {
      final favItem = WishlistItemModel.fromFavorite(
        const FavoriteItemModel(
          id: 4,
          branchId: 'branch_1793776544_352',
          categoryId: 'workshop',
          branchName: 'ABC Motors tty',
          address: '123, MG Road, Kochi',
          photo: null,
        ),
      );

      final dio = Dio();
      final dioClient = DioClient.withDio(dio);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path.contains('/user/favorites/toggle')) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "is_favorite": false,
                    "message": "Removed from favorites"
                  },
                ),
              );
            } else {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    "success": true,
                    "data": [
                      {
                        "id": 4,
                        "branch_id": "branch_1793776544_352",
                        "category_id": "workshop",
                        "branch_name": "ABC Motors tty",
                        "address": "123, MG Road, Kochi",
                        "photo": null,
                      }
                    ]
                  },
                ),
              );
            }
          },
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            wishlistRepositoryProvider.overrideWithValue(
              WishlistRepository(dioClient: dioClient),
            ),
            wishlistLoadingProvider.overrideWith((ref) => false),
            wishlistErrorProvider.overrideWith((ref) => null),
            wishlistProvider.overrideWith(
              (ref) => WishlistNotifier(
                WishlistRepository(dioClient: dioClient),
                ref,
              )..state = [favItem],
            ),
          ],
          child: const MaterialApp(
            home: WishlistScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('ABC Motors tty'), findsOneWidget);
      expect(find.text('Workshops'), findsOneWidget);
      expect(find.byType(WishlistCardWidget), findsOneWidget);

      // Verify heart icon exists
      final heartIconFinder = find.byIcon(Icons.favorite);
      expect(heartIconFinder, findsOneWidget);

      // Tap heart icon to toggle removal
      await tester.tap(heartIconFinder);
      await tester.pumpAndSettle();
    });
  });
}
