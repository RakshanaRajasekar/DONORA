import '../models/campaign.dart';
import '../models/chat_thread.dart';
import '../models/donation.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../models/donor.dart';

class SeedData {
  static List<Campaign> campaigns() {
    final now = DateTime.now();
    return [
      Campaign(
        id: 'cmp_1',
        title: 'Clean Water for Villages',
        description:
            'Installing solar-powered water purification kiosks across 12 rural communities to ensure safe drinking water year-round.',
        category: CampaignCategory.householdItems,
        goalAmount: 250000,
        startDate: now.subtract(const Duration(days: 45)),
        endDate: now.add(const Duration(days: 38)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'cmp_2',
        title: 'School Kits & Scholarships',
        description:
            'Providing backpacks, textbooks, uniforms, and annual tuition support for 300 first-generation learners.',
        category: CampaignCategory.educationalMaterials,
        goalAmount: 180000,
        startDate: now.subtract(const Duration(days: 60)),
        endDate: now.add(const Duration(days: 22)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'cmp_3',
        title: 'Mobile Health Clinics',
        description:
            'Deploying weekend diagnostic vans with essential medicines, eye checkups, and maternal care outreach.',
        category: CampaignCategory.medicalSupplies,
        goalAmount: 320000,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now.add(const Duration(days: 65)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'cmp_4',
        title: 'Community Kitchen Meals',
        description:
            'Serving fresh, nutritious daily meals to seniors, daily-wage workers, and shelter residents.',
        category: CampaignCategory.food,
        goalAmount: 120000,
        startDate: now.subtract(const Duration(days: 90)),
        endDate: now.subtract(const Duration(days: 5)),
        status: CampaignStatus.completed,
      ),
      Campaign(
        id: 'cmp_5',
        title: 'Urban Tree Plantation Drive',
        description:
            'Planting 5,000 native saplings along city lakes and school campuses with 2-year maintenance care.',
        category: CampaignCategory.others,
        goalAmount: 95000,
        startDate: now.subtract(const Duration(days: 14)),
        endDate: now.add(const Duration(days: 49)),
        status: CampaignStatus.active,
      ),
    ];
  }

  static List<Donor> donors() {
    final now = DateTime.now();
    return [
      Donor(
        id: 'dnr_1',
        name: 'Aarav Mehta',
        email: 'aarav.mehta@example.com',
        phone: '+91 98201 44120',
        address: 'Indiranagar, Bengaluru',
        tier: DonorTier.major,
        notes: 'Prefers annual impact reports and email receipts.',
        joinedAt: now.subtract(const Duration(days: 210)),
      ),
      Donor(
        id: 'dnr_2',
        name: 'Priya Nair',
        email: 'priya.nair@example.com',
        phone: '+91 98450 77321',
        address: 'Adyar, Chennai',
        tier: DonorTier.recurring,
        notes: 'Monthly supporter for education initiatives.',
        joinedAt: now.subtract(const Duration(days: 185)),
      ),
      Donor(
        id: 'dnr_3',
        name: 'GreenLeaf Technologies',
        email: 'csr@greenleaftech.com',
        phone: '+91 80 4123 9980',
        address: 'Hitech City, Hyderabad',
        tier: DonorTier.corporate,
        notes: 'CSR partner matching employee donations.',
        joinedAt: now.subtract(const Duration(days: 140)),
      ),
      Donor(
        id: 'dnr_4',
        name: 'Rohan Kulkarni',
        email: 'rohan.k@example.com',
        phone: '+91 97654 22190',
        address: 'Kothrud, Pune',
        tier: DonorTier.supporter,
        joinedAt: now.subtract(const Duration(days: 92)),
      ),
      Donor(
        id: 'dnr_5',
        name: 'Meera Sundaram',
        email: 'meera.s@example.com',
        phone: '+91 94440 88211',
        address: 'Mylapore, Chennai',
        tier: DonorTier.recurring,
        notes: 'Supports food relief and healthcare drives.',
        joinedAt: now.subtract(const Duration(days: 120)),
      ),
      Donor(
        id: 'dnr_6',
        name: 'Vikramaditya Rao',
        email: 'vikram.rao@example.com',
        phone: '+91 99001 55432',
        address: 'Jayanagar, Bengaluru',
        tier: DonorTier.major,
        joinedAt: now.subtract(const Duration(days: 75)),
      ),
    ];
  }

  static List<Donation> donations() {
    final now = DateTime.now();
    return [
      Donation(
        id: 'don_1',
        receiptNumber: 'DNR-2026-1001',
        donorId: 'dnr_3',
        campaignId: 'cmp_1',
        amount: 75000,
        date: now.subtract(const Duration(days: 2)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        notes: 'Q4 CSR grant tranche 1',
      ),
      Donation(
        id: 'don_2',
        receiptNumber: 'DNR-2026-1002',
        donorId: 'dnr_1',
        campaignId: 'cmp_3',
        amount: 50000,
        date: now.subtract(const Duration(days: 5)),
        paymentMethod: PaymentMethod.card,
        status: DonationStatus.completed,
        notes: 'For mobile diagnostic equipment',
      ),
      Donation(
        id: 'don_3',
        receiptNumber: 'DNR-2026-1003',
        donorId: 'dnr_2',
        campaignId: 'cmp_2',
        amount: 12000,
        date: now.subtract(const Duration(days: 8)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        isRecurring: true,
        notes: 'Monthly scholarship pledge',
      ),
      Donation(
        id: 'don_4',
        receiptNumber: 'DNR-2026-1004',
        donorId: 'dnr_6',
        campaignId: 'cmp_1',
        amount: 40000,
        date: now.subtract(const Duration(days: 15)),
        paymentMethod: PaymentMethod.cheque,
        status: DonationStatus.pending,
        notes: 'Cheque awaiting bank clearance',
      ),
      Donation(
        id: 'don_5',
        receiptNumber: 'DNR-2026-1005',
        donorId: 'dnr_5',
        campaignId: 'cmp_4',
        amount: 15000,
        date: now.subtract(const Duration(days: 24)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        isRecurring: true,
      ),
      Donation(
        id: 'don_6',
        receiptNumber: 'DNR-2026-1006',
        donorId: 'dnr_4',
        campaignId: 'cmp_5',
        amount: 8500,
        date: now.subtract(const Duration(days: 33)),
        paymentMethod: PaymentMethod.cash,
        status: DonationStatus.completed,
        notes: 'Collected at lake cleanup event',
      ),
      Donation(
        id: 'don_7',
        receiptNumber: 'DNR-2026-1007',
        donorId: 'dnr_3',
        campaignId: 'cmp_2',
        amount: 95000,
        date: now.subtract(const Duration(days: 52)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        notes: 'Annual school kit sponsorship',
      ),
      Donation(
        id: 'don_8',
        receiptNumber: 'DNR-2026-1008',
        donorId: 'dnr_1',
        campaignId: 'cmp_4',
        amount: 108000,
        date: now.subtract(const Duration(days: 68)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
      ),
      Donation(
        id: 'don_9',
        receiptNumber: 'DNR-2026-1009',
        donorId: 'dnr_5',
        campaignId: 'cmp_3',
        amount: 60000,
        date: now.subtract(const Duration(days: 95)),
        paymentMethod: PaymentMethod.card,
        status: DonationStatus.completed,
      ),
      Donation(
        id: 'don_10',
        receiptNumber: 'DNR-2026-1010',
        donorId: 'dnr_2',
        campaignId: 'cmp_2',
        amount: 12000,
        date: now.subtract(const Duration(days: 125)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        isRecurring: true,
      ),
      Donation(
        id: 'don_11',
        receiptNumber: 'DNR-2026-1011',
        donorId: 'dnr_4',
        campaignId: 'cmp_5',
        amount: 25000,
        date: now.subtract(const Duration(days: 155)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
      ),
    ];
  }

  static List<DonationRequest> requests() {
    final now = DateTime.now();
    return [
      DonationRequest(
        id: 'req_1',
        title: 'Dry Ration & Grocery Kits',
        requesterName: 'Sunrise Relief Shelter',
        category: CampaignCategory.food,
        description:
            'Seeking rice, lentils, cooking oil, and sealed essentials for 40 displaced families.',
        quantityNeeded: '40 family kits',
        location: 'Velachery, Chennai',
        urgency: RequestUrgency.urgent,
        status: RequestStatus.open,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      DonationRequest(
        id: 'req_2',
        title: 'School Backpacks & Notebooks',
        requesterName: 'Govt Primary School Unit 4',
        category: CampaignCategory.educationalMaterials,
        description:
            'Clean backpacks, ruled notebooks, geometry boxes, and pens for Grade 3–5 students.',
        quantityNeeded: '60 school kits',
        location: 'Jayanagar, Bengaluru',
        urgency: RequestUrgency.medium,
        status: RequestStatus.open,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      DonationRequest(
        id: 'req_3',
        title: 'First-Aid & Hygiene Supplies',
        requesterName: 'Community Health Van #2',
        category: CampaignCategory.medicalSupplies,
        description:
            'Bandages, antiseptics, thermometers, ORS packets, and basic hygiene kits.',
        quantityNeeded: '25 medical packs',
        location: 'Kothrud, Pune',
        urgency: RequestUrgency.urgent,
        status: RequestStatus.inReview,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      DonationRequest(
        id: 'req_4',
        title: 'Winter Blankets & Warm Clothes',
        requesterName: 'Hope Night Shelter',
        category: CampaignCategory.householdItems,
        description:
            'Gently used clean blankets, sweaters, and shawls for elderly shelter residents.',
        quantityNeeded: '50 blankets',
        location: 'Hitech City, Hyderabad',
        urgency: RequestUrgency.low,
        status: RequestStatus.open,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ];
  }

  static List<DonationPost> posts() {
    final now = DateTime.now();
    return [
      DonationPost(
        id: 'pst_1',
        title: '20 Gently Used Storybooks & Novels',
        donorName: 'Priya Nair',
        category: CampaignCategory.books,
        condition: ItemCondition.gentlyUsed,
        description:
            'English and Tamil storybooks suitable for ages 8–14. Clean pages, packed in one sturdy box.',
        quantity: '20 books',
        location: 'Adyar, Chennai',
        pickupAvailable: true,
        status: PostStatus.available,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      DonationPost(
        id: 'pst_2',
        title: 'Unopened Rice & Lentil Packs',
        donorName: 'Aarav Mehta',
        category: CampaignCategory.food,
        condition: ItemCondition.newItem,
        description:
            'Sealed 1 kg packs of rice, toor dal, and wheat flour with 8+ months shelf life remaining.',
        quantity: '15 packs (15 kg)',
        location: 'Indiranagar, Bengaluru',
        pickupAvailable: true,
        status: PostStatus.available,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<ChatThread> chatThreads() {
    final now = DateTime.now();
    return [
      ChatThread(
        id: 'cht_1',
        relatedId: 'req_1',
        title: 'Dry Ration & Grocery Kits',
        contextLabel: 'Donation Request',
        donorName: 'Aarav Mehta',
        receiverName: 'Sunrise Relief Shelter',
        category: CampaignCategory.food,
        updatedAt: now.subtract(const Duration(minutes: 28)),
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'cmsg_1',
            senderName: 'Aarav Mehta',
            senderRole: 'Donor',
            text:
                'Hi! I have 20 sealed rice and lentil kits ready. Can I drop them off today around 5 PM?',
            sentAt: now.subtract(const Duration(hours: 2)),
          ),
          ChatMessage(
            id: 'cmsg_2',
            senderName: 'Sunrise Relief Shelter',
            senderRole: 'Receiver',
            text:
                'Yes, please! Our coordinator will be at the Velachery main gate at 5 PM. Thank you so much!',
            sentAt: now.subtract(const Duration(minutes: 28)),
          ),
        ],
      ),
      ChatThread(
        id: 'cht_2',
        relatedId: 'pst_1',
        title: '20 Gently Used Storybooks & Novels',
        contextLabel: 'Posted Item',
        donorName: 'Priya Nair',
        receiverName: 'Govt Primary School Unit 4',
        category: CampaignCategory.books,
        updatedAt: now.subtract(const Duration(hours: 4)),
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'cmsg_3',
            senderName: 'Govt Primary School Unit 4',
            senderRole: 'Receiver',
            text:
                'Hello Priya, our Grade 4 library would love these storybooks. Is pickup from Adyar possible?',
            sentAt: now.subtract(const Duration(hours: 5)),
          ),
          ChatMessage(
            id: 'cmsg_4',
            senderName: 'Priya Nair',
            senderRole: 'Donor',
            text:
                'Definitely! They are packed in one box and ready whenever your volunteer arrives.',
            sentAt: now.subtract(const Duration(hours: 4)),
          ),
        ],
      ),
    ];
  }
}
