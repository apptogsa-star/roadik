import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/reels/authoring/reel_authoring_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

void main() {
  late Map<String, dynamic> responses;
  late Map<String, dynamic> authenticatedResponses;

  setUpAll(() {
    final file = File(
      'docs/roadik_api_contract/live_responses_2026-11-20.json',
    );
    final fixture = Map<String, dynamic>.from(
      jsonDecode(file.readAsStringSync()) as Map,
    );
    responses = Map<String, dynamic>.from(fixture['responses'] as Map);

    final authenticatedFile = File(
      'docs/roadik_api_contract/authenticated_get_responses_2026-11-20.json',
    );
    final authenticatedFixture = Map<String, dynamic>.from(
      jsonDecode(authenticatedFile.readAsStringSync()) as Map,
    );
    authenticatedResponses = Map<String, dynamic>.from(
      authenticatedFixture['responses'] as Map,
    );
  });

  Map<String, dynamic> body(String endpoint) =>
      Map<String, dynamic>.from(responses[endpoint]['response'] as Map);

  Map<String, dynamic> authenticatedBody(String endpoint) =>
      Map<String, dynamic>.from(
        authenticatedResponses[endpoint]['response'] as Map,
      );

  test(
    'live Feed response preserves vehicle, media, CTA and social fields',
    () {
      final page = FeedPage.fromData(
        body('GET /v1/feed')['data'] as Map<String, dynamic>,
      );
      final reel = page.items.first;

      expect(page.tab, 'for_you');
      expect(page.tabs, contains('following'));
      expect(reel.intent, 'rental');
      expect(reel.make, 'Hyundai');
      expect(reel.model, 'Tucson');
      expect(reel.year, 2021);
      expect(reel.price, 87000);
      expect(reel.mediaMode, 'video');
      expect(reel.mediaRatioCompliant, isTrue);
      expect(reel.viewsCount, greaterThan(0));
      expect(reel.overlayCtaLabel, 'عرض الإيجار');
    },
  );

  test('business and category list responses retain server metadata', () {
    final businesses = body('GET /v1/businesses');
    final business = BusinessSummary.fromJson(
      Map<String, dynamic>.from((businesses['data'] as List).first as Map),
    );
    expect(business.id, isNotNull);
    expect(business.tagline, isNotEmpty);
    expect(business.followersCount, greaterThan(0));

    final categories = body('GET /v1/categories')['data'] as Map;
    final category = DiscoveryCategory.fromJson(
      Map<String, dynamic>.from(
        (categories['categories'] as List).first as Map,
      ),
    );
    expect(category.description, isNotNull);
    expect(category.imageUrl, startsWith('https://'));
    expect(category.depth, 0);
    expect(category.children, isNotEmpty);
  });

  test('business detail retains review, branch and service CTA contract', () {
    final wrapper = body('GET /v1/businesses/{slug}')['data'] as Map;
    final detail = BusinessDetail.fromJson(
      Map<String, dynamic>.from(wrapper['business'] as Map),
    );
    expect(detail.id, isNotNull);
    expect(detail.reelsTotalCount, 1);
    expect(detail.leadPrompts, isNotEmpty);
    expect(detail.branches.single.id, isNotNull);
    expect(detail.branches.single.latitude, isNull); // redacted fixture value
    expect(detail.reviews.single.createdAt, isNotNull);
    expect(detail.reviews.single.status, isNotNull);

    final reviews =
        body('GET /v1/businesses/{business}/reviews')['data'] as List;
    final review = BusinessReview.fromJson(
      Map<String, dynamic>.from(reviews.first as Map),
    );
    expect(review.id, isNotNull);
    expect(review.rating, 5);
    expect(review.authorName, 'Sample user');
  });

  test('vehicle catalog models keep generation and trim descriptors', () {
    Map<String, dynamic> firstItem(String key) => Map<String, dynamic>.from(
      ((body(key)['data'] as Map)['items'] as List).first as Map,
    );

    final model = ReelCatalogOption.fromJson(
      firstItem('GET /v1/vehicle/models'),
    );
    final generation = ReelCatalogOption.fromJson(
      firstItem('GET /v1/vehicle/generations'),
    );
    final trim = ReelCatalogOption.fromJson(firstItem('GET /v1/vehicle/trims'));
    final mileage = ReelCatalogOption.fromJson(
      firstItem('GET /v1/vehicle/mileage-bands'),
    );

    expect(model.slug, isNotEmpty);
    expect(generation.yearRange, isNotEmpty);
    expect(generation.startYear, isNotNull);
    expect(trim.transmissionLabel, isNotNull);
    expect(mileage.id, isNotNull);
    expect(mileage.label, isNotEmpty);
  });

  test('authenticated chat reads preserve session and sender metadata', () {
    final inbox = authenticatedBody('GET /v1/chats (authenticated)');
    final sessionJson = Map<String, dynamic>.from(
      (inbox['data'] as List).first as Map,
    );
    final session = LeadChatSession.fromJson(sessionJson);
    expect(session.reference, 'CHAT_REFERENCE_REDACTED');
    expect(session.createdAt, isNotNull);
    expect(session.counterpartyType, isNotEmpty);
    expect(session.counterpartySlug, isNotEmpty);
    expect(session.counterpartyId, isNotNull);

    final messages = authenticatedBody(
      'GET /v1/chats/{reference}/messages (authenticated)',
    );
    final message = LeadChatMessage.fromJson(
      Map<String, dynamic>.from((messages['data'] as List).first as Map),
    );
    expect(message.id, isNotEmpty);
    expect(message.senderUserId, isNotNull);
    expect(message.createdAt, isNotNull);
    expect(message.message, 'Sample message');
  });
}
