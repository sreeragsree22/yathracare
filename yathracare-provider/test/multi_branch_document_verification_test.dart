import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathracare_provider/core/config/app_router.dart';
import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/document_verification_screen.dart';
import 'package:yathracare_provider/features/onboarding/providers/onboarding_providers.dart';

class FakeBranchListNotifier extends BranchListNotifier {
  final List<BranchModel> initialBranches;
  FakeBranchListNotifier(this.initialBranches);

  @override
  List<BranchModel> build() => initialBranches;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Multi-Branch Document Verification Flow Tests', () {
    test('1. Branch verification documents are marked optional (isRequired == false)', () {
      final container = ProviderContainer(
        overrides: [
          branchesProvider.overrideWith(() => FakeBranchListNotifier([
            const BranchModel(
              id: 'branch_main',
              name: 'Main Branch Kochi',
              isPrimary: true,
              enabledServiceCategoryIds: {'workshop'},
            ),
            const BranchModel(
              id: 'branch_trivandrum',
              name: 'Trivandrum Branch',
              isPrimary: false,
              enabledServiceCategoryIds: {'workshop'},
            ),
          ])),
        ],
      );

      final docsNotifier = container.read(perServiceDocumentsProvider.notifier);

      final branchDocs = docsNotifier.getDocuments(
        'workshop',
        'Workshop',
        branchId: 'branch_main',
      );

      expect(branchDocs, isNotEmpty);
      for (final doc in branchDocs) {
        expect(
          doc.isRequired,
          isFalse,
          reason: '${doc.id} must NOT be marked as required',
        );
        expect(
          doc.subtitle.toLowerCase(),
          contains('optional'),
          reason: '${doc.id} subtitle should indicate it is optional',
        );
      }
    });

    testWidgets(
        '2. Sequential branch document upload: badges show actual names, sequential NEXT -> CONTINUE',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final branches = [
        const BranchModel(
          id: 'b_main',
          name: 'Main Branch',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'b_kochi',
          name: 'Kochi Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'b_trivandrum',
          name: 'Trivandrum Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ];

      bool navigatedToProfile = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(() => FakeBranchListNotifier(branches)),
            selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
            activeServiceTabProvider.overrideWith((ref) => 'workshop'),
          ],
          child: MaterialApp(
            onGenerateRoute: (settings) {
              if (settings.name == AppRouter.providerProfile) {
                navigatedToProfile = true;
                return MaterialPageRoute(
                  builder: (_) => const Scaffold(body: Text('Profile Screen')),
                );
              }
              return MaterialPageRoute(
                builder: (_) => const DocumentVerificationScreen(),
              );
            },
            home: const DocumentVerificationScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Top badges display actual user-entered branch names
      expect(find.text('Main Branch'), findsWidgets);
      expect(find.text('Kochi Branch'), findsWidgets);
      expect(find.text('Trivandrum Branch'), findsWidgets);
      // No "All Locations" chip
      expect(find.textContaining('All Locations'), findsNothing);

      // Initially on Branch 1: Main Branch (display its document upload section)
      expect(find.text('Branch Verification: Main Branch'), findsOneWidget);
      expect(find.text('Branch Verification: Kochi Branch'), findsNothing);

      // Branch 1 has NEXT button (non-last branch)
      expect(find.text('NEXT'), findsOneWidget);
      expect(find.text('CONTINUE'), findsNothing);

      // Tap NEXT -> Advances to Branch 2: Kochi Branch
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      expect(find.text('Branch Verification: Kochi Branch'), findsOneWidget);
      expect(find.text('Branch Verification: Main Branch'), findsNothing);
      expect(find.text('NEXT'), findsOneWidget);

      // Tap NEXT -> Advances to Branch 3: Trivandrum Branch (last branch)
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      expect(find.text('Branch Verification: Trivandrum Branch'), findsOneWidget);
      expect(find.text('Branch Verification: Kochi Branch'), findsNothing);
      // Last branch shows CONTINUE
      expect(find.text('CONTINUE'), findsOneWidget);
      expect(find.text('NEXT'), findsNothing);

      // Tap CONTINUE -> Navigates to AppRouter.providerProfile even without uploading branch docs
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();

      expect(navigatedToProfile, isTrue);
      expect(find.text('Profile Screen'), findsOneWidget);
    });

    testWidgets('3. Directly clicking branch badge switches to that branch upload section',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final branches = [
        const BranchModel(
          id: 'b_1',
          name: 'North Bay Branch',
          isPrimary: true,
          enabledServiceCategoryIds: {'workshop'},
        ),
        const BranchModel(
          id: 'b_2',
          name: 'South Hub Branch',
          isPrimary: false,
          enabledServiceCategoryIds: {'workshop'},
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            branchesProvider.overrideWith(() => FakeBranchListNotifier(branches)),
            selectedBusinessTypesProvider.overrideWith((ref) => {'workshop'}),
            activeServiceTabProvider.overrideWith((ref) => 'workshop'),
          ],
          child: const MaterialApp(
            home: DocumentVerificationScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Branch Verification: North Bay Branch'), findsOneWidget);

      // Tap South Hub Branch badge
      await tester.tap(find.byKey(const ValueKey('doc_branch_badge_b_2_1')));
      await tester.pumpAndSettle();

      expect(find.text('Branch Verification: South Hub Branch'), findsOneWidget);
      expect(find.text('Branch Verification: North Bay Branch'), findsNothing);
      expect(find.text('CONTINUE'), findsOneWidget);
    });
  });
}
