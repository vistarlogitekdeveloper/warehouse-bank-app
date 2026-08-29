import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/india_geo_data.dart';
import '../../core/models/warehouse_model.dart';
import '../../core/providers/warehouse_provider.dart';
import '../../core/theme/vistar_tokens.dart';
import '../../core/widgets/vistar_components.dart';

class AddEditWarehouseScreen extends StatefulWidget {
  final WarehouseModel? existingWarehouse;

  const AddEditWarehouseScreen({super.key, this.existingWarehouse});

  @override
  State<AddEditWarehouseScreen> createState() => _AddEditWarehouseScreenState();
}

class _StepInfo {
  final String title;
  final IconData icon;
  final String subtitle;
  const _StepInfo({required this.title, required this.icon, required this.subtitle});
}

class _AddEditWarehouseScreenState extends State<AddEditWarehouseScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  int _currentStep = 0;
  static const int _totalSteps = 5;

  int get _safeStep {
    final dynamic s = _currentStep;
    if (s is int) {
      return s.clamp(0, _totalSteps - 1);
    }
    return 0;
  }

  static const List<_StepInfo> _stepMeta = [
    _StepInfo(title: 'Identity & Location', icon: Icons.location_on_rounded, subtitle: 'Facility name, region & address'),
    _StepInfo(title: 'Photos & Media', icon: Icons.photo_library_rounded, subtitle: 'Min 6 site verification photos'),
    _StepInfo(title: 'Space & Floor Load', icon: Icons.square_foot_rounded, subtitle: 'Area capacity & floor metrics'),
    _StepInfo(title: 'Infrastructure & Specs', icon: Icons.precision_manufacturing_rounded, subtitle: 'Crane, docks & office specs'),
    _StepInfo(title: 'Stakeholders & Notes', icon: Icons.contacts_rounded, subtitle: 'Owner contacts & internal remarks'),
  ];

  // Step 1: Location & Identity
  String _selectedZone = 'West Region';
  String _selectedState = 'Maharashtra';
  String _selectedDistrict = 'Thane (Bhiwandi / Kalyan / Dombivli)';
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _googleLocationCtrl = TextEditingController();

  // Step 2: Photos (Min 6)
  final List<String> _photos = [];
  final TextEditingController _newPhotoUrlCtrl = TextEditingController();
  bool _isUploadingPhotos = false;

  // Step 3: Space & Floor Load
  final TextEditingController _totalSizeCtrl = TextEditingController();
  final TextEditingController _availableSpaceCtrl = TextEditingController();
  final TextEditingController _floorLoadCtrl = TextEditingController();

  // Step 4: Infrastructure & Safety
  bool _fireNoc = false;
  bool _craneAvailable = false;
  final TextEditingController _craneCapacityCtrl = TextEditingController();
  bool _suitableForCrane = false;
  final TextEditingController _shuttersCtrl = TextEditingController(text: '0');
  final TextEditingController _docksCtrl = TextEditingController(text: '0');
  final TextEditingController _dockLevelersCtrl = TextEditingController(text: '0');
  bool _officeSetupAvailable = false;
  final TextEditingController _officeAreaCtrl = TextEditingController();

  // Step 5: Contacts & Notes
  final TextEditingController _ownerNameCtrl = TextEditingController();
  final TextEditingController _ownerContactCtrl = TextEditingController();
  final TextEditingController _brokerNameCtrl = TextEditingController();
  final TextEditingController _brokerContactCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  bool _isSubmitting = false;

  final List<String> _sampleDefaultWarehousePhotos = [
    'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1553413077-190dd305871c?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1587293852726-70cdb56c2866?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1578575437130-527eed3abbec?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1616401784845-180882ba9ba8?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1565610222536-ef125c59da2e?auto=format&fit=crop&w=1200&q=80',
  ];

  @override
  void initState() {
    super.initState();
    final ex = widget.existingWarehouse;

    if (ex != null) {
      _nameCtrl.text = ex.name;
      _codeCtrl.text = ex.code;
      _addressCtrl.text = ex.detailedAddress;
      _googleLocationCtrl.text = ex.googleLocation;
      _totalSizeCtrl.text = ex.totalSize > 0 ? (ex.totalSize % 1 == 0 ? ex.totalSize.toInt().toString() : ex.totalSize.toString()) : '';
      _availableSpaceCtrl.text = ex.availableSpace > 0 ? (ex.availableSpace % 1 == 0 ? ex.availableSpace.toInt().toString() : ex.availableSpace.toString()) : '';
      _floorLoadCtrl.text = ex.floorLoadCapacity?.toString() ?? '';
      _ownerNameCtrl.text = ex.ownerName;
      _ownerContactCtrl.text = ex.ownerContact;
      _brokerNameCtrl.text = ex.brokerName ?? '';
      _brokerContactCtrl.text = ex.brokerContact ?? '';
      _craneCapacityCtrl.text = ex.craneCapacityTons?.toString() ?? '';
      _shuttersCtrl.text = ex.noOfShutters.toString();
      _docksCtrl.text = ex.noOfDocks.toString();
      _dockLevelersCtrl.text = ex.noOfDockLevelers.toString();
      _officeAreaCtrl.text = ex.officeAreaSqFt?.toString() ?? '';
      _notesCtrl.text = ex.notes ?? '';

      _selectedZone = IndiaGeoData.toDisplayZone(ex.zone);
      _selectedState = ex.state;
      _selectedDistrict = ex.district;
      _fireNoc = ex.fireNoc;
      _craneAvailable = ex.craneAvailable;
      _suitableForCrane = ex.suitableForCrane;
      _officeSetupAvailable = ex.officeSetupAvailable;
      _photos.addAll(ex.photos.map((p) => p.url));
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _addressCtrl.dispose();
    _googleLocationCtrl.dispose();
    _newPhotoUrlCtrl.dispose();
    _totalSizeCtrl.dispose();
    _availableSpaceCtrl.dispose();
    _floorLoadCtrl.dispose();
    _ownerNameCtrl.dispose();
    _ownerContactCtrl.dispose();
    _brokerNameCtrl.dispose();
    _brokerContactCtrl.dispose();
    _craneCapacityCtrl.dispose();
    _shuttersCtrl.dispose();
    _docksCtrl.dispose();
    _dockLevelersCtrl.dispose();
    _officeAreaCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingWarehouse != null;
    final allStates = IndiaGeoData.allStates;
    final availableDistricts = IndiaGeoData.getDistrictsForState(_selectedState);

    if (!availableDistricts.contains(_selectedDistrict) && availableDistricts.isNotEmpty) {
      _selectedDistrict = availableDistricts.first;
    }

    final safeStep = _safeStep;
    final currentMeta = _stepMeta[safeStep];

    return Scaffold(
      backgroundColor: VistarTokens.getBg(context),
      appBar: AppBar(
        backgroundColor: VistarTokens.getBg2(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: VistarTokens.getText(context)),
          onPressed: () {
            if (safeStep > 0) {
              _goToStep(safeStep - 1);
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit Warehouse' : 'Register Warehouse',
              style: VistarTokens.display(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText(context),
              ),
            ),
            Text(
              'Step ${safeStep + 1} of $_totalSteps: ${currentMeta.title}',
              style: VistarTokens.body(
                fontSize: 11.5,
                color: VistarTokens.pink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: VistarTokens.pink.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: VistarTokens.pink.withValues(alpha: 0.3)),
            ),
            child: Text(
              '${((safeStep + 1) / _totalSteps * 100).toInt()}%',
              style: VistarTokens.body(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: VistarTokens.pink,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (safeStep + 1) / _totalSteps,
            backgroundColor: VistarTokens.getLine(context),
            valueColor: const AlwaysStoppedAnimation<Color>(VistarTokens.pink),
            minHeight: 4,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Mobile Top Stepper Bar
            _buildMobileStepIndicator(safeStep),

            // Step Content Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1Location(allStates, availableDistricts),
                  _buildStep2Photos(),
                  _buildStep3SpaceAndFloorLoad(),
                  _buildStep4Infrastructure(),
                  _buildStep5ContactsAndNotes(),
                ],
              ),
            ),

            // Sticky Mobile Bottom Action Bar
            _buildMobileStickyBottomBar(isEditing, safeStep),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // Mobile Top Step Indicator Chips
  // -------------------------------------------------------------
  Widget _buildMobileStepIndicator(int safeStep) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: VistarTokens.getSurface(context),
        border: Border(bottom: BorderSide(color: VistarTokens.getLine(context), width: 0.5)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_totalSteps, (index) {
            final isDone = index < safeStep;
            final isCurrent = index == safeStep;
            final meta = _stepMeta[index];

            return InkWell(
              onTap: () {
                if (index < safeStep || _validateStep(safeStep)) {
                  _goToStep(index);
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? VistarTokens.pink
                      : (isDone ? VistarTokens.ok.withValues(alpha: 0.15) : VistarTokens.getSurface2(context)),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isCurrent
                        ? VistarTokens.pink
                        : (isDone ? VistarTokens.ok.withValues(alpha: 0.5) : VistarTokens.getLine(context)),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDone ? Icons.check_circle_rounded : meta.icon,
                      size: 13,
                      color: isCurrent ? Colors.white : (isDone ? VistarTokens.ok : VistarTokens.getText3(context)),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${index + 1}. ${meta.title.split(' ').first}',
                      style: VistarTokens.body(
                        fontSize: 11.5,
                        fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                        color: isCurrent ? Colors.white : (isDone ? VistarTokens.ok : VistarTokens.getText2(context)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // Step 1: Identity & Location (1-4)
  // -------------------------------------------------------------
  Widget _buildStep1Location(List<String> allStates, List<String> availableDistricts) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            stepNumber: 1,
            title: 'Property Identity & Location',
            subtitle: 'Enter warehouse name, operational region and location details across India.',
          ),
          const SizedBox(height: 18),

          _buildMobileInputCard(
            title: 'Facility Identification',
            children: [
              _buildMobileField(
                controller: _nameCtrl,
                label: 'Warehouse Facility Title *',
                hintText: 'e.g. Apex Multi-Modal Logistics Park',
                icon: Icons.business_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter warehouse name' : null,
              ),
              const SizedBox(height: 12),
              _buildMobileField(
                controller: _codeCtrl,
                label: 'Facility Code (Optional)',
                hintText: 'e.g. WH-1042 (Auto-generated if blank)',
                icon: Icons.tag_rounded,
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Geographical Parameters (1-4)',
            children: [
              // Zone Selector
              _buildDropdownField<String>(
                label: 'Operational Zone / Region *',
                value: IndiaGeoData.allZones.contains(_selectedZone) ? _selectedZone : 'North Region',
                items: IndiaGeoData.allZones.map((z) {
                  return DropdownMenuItem(
                    value: z,
                    child: Row(
                      children: [
                        VistarPill.zone(z),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedZone = val ?? 'North Region'),
              ),
              const SizedBox(height: 12),

              // State Selector
              _buildDropdownField<String>(
                label: '1. State / UT * (${allStates.length} Available)',
                value: allStates.contains(_selectedState) ? _selectedState : allStates.first,
                items: allStates.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedState = val;
                      _selectedZone = IndiaGeoData.getZoneForState(val);
                      final dists = IndiaGeoData.getDistrictsForState(val);
                      _selectedDistrict = dists.isNotEmpty ? dists.first : 'Central District';
                    });
                  }
                },
              ),
              const SizedBox(height: 12),

              // District Selector
              _buildDropdownField<String>(
                label: '2. District * (${availableDistricts.length} Available)',
                value: availableDistricts.contains(_selectedDistrict)
                    ? _selectedDistrict
                    : (availableDistricts.isNotEmpty ? availableDistricts.first : null),
                items: availableDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDistrict = val);
                },
              ),
              const SizedBox(height: 12),

              // Detailed Address
              _buildMobileField(
                controller: _addressCtrl,
                label: '3. Detailed Physical Address & Landmark *',
                hintText: 'e.g. Plot No. 42-B, Industrial Corridor, Near Toll Plaza',
                icon: Icons.location_city_rounded,
                maxLines: 2,
                validator: (v) => (v == null || v.trim().length < 5) ? 'Please enter detailed address' : null,
              ),
              const SizedBox(height: 12),

              // Google Maps Location Link / GPS
              _buildMobileField(
                controller: _googleLocationCtrl,
                label: '4. Google Maps Link / GPS Coordinates *',
                hintText: 'e.g. https://maps.app.goo.gl/... or 19.2968, 73.0631',
                icon: Icons.pin_drop_rounded,
                keyboardType: TextInputType.url,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter location link or coordinates' : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Step 2: Photos & Media (5 - Min 6)
  // -------------------------------------------------------------
  Widget _buildStep2Photos() {
    final photoCount = _photos.length;
    final isComplete = photoCount >= 6;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            stepNumber: 2,
            title: '5. Warehouse Photos & Media',
            subtitle: 'Upload a minimum of 6 clear photos of the facility for verification audit.',
          ),
          const SizedBox(height: 16),

          // Upload Progress Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isComplete ? VistarTokens.ok.withValues(alpha: 0.12) : VistarTokens.pink.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              border: Border.all(color: isComplete ? VistarTokens.ok : VistarTokens.pink, width: 1.2),
            ),
            child: Row(
              children: [
                Icon(
                  isComplete ? Icons.verified_rounded : Icons.info_outline_rounded,
                  color: isComplete ? VistarTokens.ok : VistarTokens.pink,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isComplete ? 'Photo Requirement Satisfied' : 'Verification Requirement',
                        style: VistarTokens.body(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isComplete ? VistarTokens.ok : VistarTokens.pink,
                        ),
                      ),
                      Text(
                        '$photoCount of 6 Minimum Photos Added ${isComplete ? "(Verified)" : "(Add ${6 - photoCount} more)"}',
                        style: VistarTokens.body(fontSize: 12, color: VistarTokens.getText2(context)),
                      ),
                    ],
                  ),
                ),
                VistarPill(
                  label: '$photoCount / 6',
                  color: isComplete ? VistarTokens.ok : VistarTokens.bad,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Primary Mobile Upload Button
          InkWell(
            onTap: _isUploadingPhotos ? null : _pickAndUploadLocalPhotos,
            borderRadius: BorderRadius.circular(VistarTokens.rMd),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                borderRadius: BorderRadius.circular(VistarTokens.rMd),
                border: Border.all(color: VistarTokens.pink, width: 1.8),
              ),
              child: Column(
                children: [
                  if (_isUploadingPhotos)
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(VistarTokens.pink)),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VistarTokens.pink.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_a_photo_rounded, size: 28, color: VistarTokens.pink),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    _isUploadingPhotos ? 'Uploading & Processing Photos...' : 'Tap to Browse & Upload Photos',
                    style: VistarTokens.body(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: VistarTokens.getText(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select multiple photos from Gallery or Files (JPG, PNG, WEBP)',
                    textAlign: TextAlign.center,
                    style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.getText3(context)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Secondary URL addition
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newPhotoUrlCtrl,
                  style: VistarTokens.body(color: VistarTokens.getText(context), fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Or paste image link (https://...)',
                    hintStyle: VistarTokens.body(color: VistarTokens.getText3(context), fontSize: 12),
                    filled: true,
                    fillColor: VistarTokens.getSurface2(context),
                    prefixIcon: const Icon(Icons.link_rounded, size: 18, color: VistarTokens.pink),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(VistarTokens.rSm),
                      borderSide: BorderSide(color: VistarTokens.getLine(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(VistarTokens.rSm),
                      borderSide: const BorderSide(color: VistarTokens.pink, width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) => _addPhotoUrl(),
                ),
              ),
              const SizedBox(width: 8),
              VistarButton(
                label: 'Add',
                onPressed: _addPhotoUrl,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Quick fill 6 sample photos button
          Center(
            child: TextButton.icon(
              onPressed: _fillSamplePhotos,
              icon: const Icon(Icons.auto_awesome_rounded, size: 16, color: VistarTokens.pink),
              label: Text(
                '✨ Quick-Fill 6 Sample Industrial Photos',
                style: VistarTokens.body(fontSize: 12.5, fontWeight: FontWeight.w700, color: VistarTokens.pink),
              ),
            ),
          ),

          if (_photos.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Attached Photos (${_photos.length})',
              style: VistarTokens.body(fontSize: 13, fontWeight: FontWeight.w800, color: VistarTokens.getText(context)),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.1,
              ),
              itemCount: _photos.length,
              itemBuilder: (context, idx) {
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(VistarTokens.rSm),
                        border: Border.all(
                          color: idx == 0 ? VistarTokens.pink : VistarTokens.getLine(context),
                          width: idx == 0 ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      width: double.infinity,
                      height: double.infinity,
                      child: _buildPhotoThumbnail(_photos[idx]),
                    ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          idx == 0 ? 'COVER' : '#${idx + 1}',
                          style: VistarTokens.body(
                            color: idx == 0 ? VistarTokens.pink : Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _photos.removeAt(idx));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: VistarTokens.bad,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 11, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Step 3: Space, Capacity & Floor Load (6-7, Floor Load)
  // -------------------------------------------------------------
  Widget _buildStep3SpaceAndFloorLoad() {
    final total = double.tryParse(_totalSizeCtrl.text) ?? 0.0;
    final available = double.tryParse(_availableSpaceCtrl.text) ?? 0.0;
    final occupied = (total - available).clamp(0.0, total);
    final occupiedPct = total > 0 ? (occupied / total * 100).clamp(0.0, 100.0) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            stepNumber: 3,
            title: 'Space & Floor Load Capacity',
            subtitle: 'Enter facility dimensions, immediately available vacant area, and floor engineering load.',
          ),
          const SizedBox(height: 18),

          _buildMobileInputCard(
            title: 'Space Dimensions (sq. ft.)',
            children: [
              _buildMobileField(
                controller: _totalSizeCtrl,
                label: '6. Total Warehouse Size (sq. ft.) *',
                hintText: 'e.g. 150000',
                icon: Icons.aspect_ratio_rounded,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter total size';
                  final val = double.tryParse(v);
                  if (val == null || val <= 0) return 'Must be a positive number';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildMobileField(
                controller: _availableSpaceCtrl,
                label: '7. Available Vacant Space (sq. ft.) *',
                hintText: 'e.g. 75000',
                icon: Icons.event_available_rounded,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter available space';
                  final val = double.tryParse(v);
                  if (val == null || val < 0) return 'Cannot be negative';
                  final t = double.tryParse(_totalSizeCtrl.text);
                  if (t != null && val > t) return 'Cannot exceed total size ($t sq.ft)';
                  return null;
                },
              ),
            ],
          ),

          if (total > 0) ...[
            const SizedBox(height: 16),
            // Mobile Visual Occupancy Meter
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                borderRadius: BorderRadius.circular(VistarTokens.rSm),
                border: Border.all(color: VistarTokens.getLine(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Space Utilization Overview',
                        style: VistarTokens.body(fontSize: 12.5, fontWeight: FontWeight.w700, color: VistarTokens.getText(context)),
                      ),
                      Text(
                        '${occupiedPct.toStringAsFixed(1)}% Occupied',
                        style: VistarTokens.body(fontSize: 12, fontWeight: FontWeight.w800, color: VistarTokens.pink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: occupiedPct / 100,
                      backgroundColor: VistarTokens.ok.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(VistarTokens.pink),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: VistarTokens.pink, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('Occupied: ${occupied.toInt()} sq.ft', style: VistarTokens.body(fontSize: 11, color: VistarTokens.getText3(context))),
                        ],
                      ),
                      Row(
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: VistarTokens.ok, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('Available: ${available.toInt()} sq.ft', style: VistarTokens.body(fontSize: 11, color: VistarTokens.ok, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Floor Engineering Capacity',
            children: [
              _buildMobileField(
                controller: _floorLoadCtrl,
                label: 'Floor Load Capacity (Tons/sq.m)',
                hintText: 'e.g. 5.0 (FM2 Laser Screed Flooring)',
                icon: Icons.layers_rounded,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 8),
              Text(
                'Supports high-density racking & heavy material handling equipment (MHE).',
                style: VistarTokens.body(fontSize: 11.5, color: VistarTokens.getText3(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Step 4: Infrastructure, Docks & Crane (10-16)
  // -------------------------------------------------------------
  Widget _buildStep4Infrastructure() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            stepNumber: 4,
            title: 'Infrastructure & Safety Specs',
            subtitle: 'Configure fire NOC, crane availability, loading bays, dock levelers and admin office.',
          ),
          const SizedBox(height: 18),

          _buildMobileInputCard(
            title: 'Safety & Crane Readiness (10-12)',
            children: [
              _buildMobileToggleTile(
                title: '10. Fire NOC Certified',
                subtitle: 'Facility meets statutory fire safety & hydrant standards',
                icon: Icons.local_fire_department_rounded,
                activeColor: VistarTokens.ok,
                value: _fireNoc,
                onChanged: (v) => setState(() => _fireNoc = v),
              ),
              const Divider(height: 20),
              _buildMobileToggleTile(
                title: '11. Crane Installed on Site',
                subtitle: 'Overhead / Gantry crane currently operational',
                icon: Icons.precision_manufacturing_rounded,
                activeColor: VistarTokens.pink,
                value: _craneAvailable,
                onChanged: (v) => setState(() => _craneAvailable = v),
              ),
              if (_craneAvailable) ...[
                const SizedBox(height: 10),
                _buildMobileField(
                  controller: _craneCapacityCtrl,
                  label: 'Crane Capacity (Tons)',
                  hintText: 'e.g. 15',
                  icon: Icons.fitness_center_rounded,
                  keyboardType: TextInputType.number,
                ),
              ],
              const Divider(height: 20),
              _buildMobileToggleTile(
                title: '12. Suitable for Crane',
                subtitle: 'Column structure supports future crane installation',
                icon: Icons.architecture_rounded,
                activeColor: VistarTokens.info,
                value: _suitableForCrane,
                onChanged: (v) => setState(() => _suitableForCrane = v),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Loading Bays & Levelers (13-15)',
            children: [
              _buildMobileField(
                controller: _shuttersCtrl,
                label: '13. Number of Shutters',
                hintText: '0',
                icon: Icons.door_sliding_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildMobileField(
                controller: _docksCtrl,
                label: '14. Number of Loading Docks',
                hintText: '0',
                icon: Icons.local_shipping_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildMobileField(
                controller: _dockLevelersCtrl,
                label: '15. Dock_Levelers',
                hintText: '0',
                icon: Icons.tune_rounded,
                keyboardType: TextInputType.number,
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Administrative Office Setup (16)',
            children: [
              _buildMobileToggleTile(
                title: '16. Office Setup Available',
                subtitle: 'Built-in administrative office / cabins on premises',
                icon: Icons.desk_rounded,
                activeColor: VistarTokens.amber,
                value: _officeSetupAvailable,
                onChanged: (v) => setState(() => _officeSetupAvailable = v),
              ),
              if (_officeSetupAvailable) ...[
                const SizedBox(height: 10),
                _buildMobileField(
                  controller: _officeAreaCtrl,
                  label: 'Office Area (sq. ft.)',
                  hintText: 'e.g. 2500',
                  icon: Icons.meeting_room_rounded,
                  keyboardType: TextInputType.number,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Step 5: Stakeholders & Notes (8-9, Notes)
  // -------------------------------------------------------------
  Widget _buildStep5ContactsAndNotes() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            stepNumber: 5,
            title: 'Stakeholder Contacts & Notes',
            subtitle: 'Direct ownership contact numbers and internal operational remarks.',
          ),
          const SizedBox(height: 18),

          _buildMobileInputCard(
            title: 'Direct Property Owner (8)',
            children: [
              _buildMobileField(
                controller: _ownerNameCtrl,
                label: '8. Owner Full Name *',
                hintText: 'e.g. Rajesh Singhania',
                icon: Icons.person_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Owner name is required' : null,
              ),
              const SizedBox(height: 12),
              _buildMobileField(
                controller: _ownerContactCtrl,
                label: 'Owner Contact Phone / Email *',
                hintText: '+91 98201 12345',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Owner contact is required' : null,
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Broker Representative (9 - Optional)',
            children: [
              _buildMobileField(
                controller: _brokerNameCtrl,
                label: '9. Broker Name (Optional)',
                hintText: 'e.g. Amit Mehta',
                icon: Icons.support_agent_rounded,
              ),
              const SizedBox(height: 12),
              _buildMobileField(
                controller: _brokerContactCtrl,
                label: 'Broker Phone / Contact',
                hintText: '+91 99887 76655',
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMobileInputCard(
            title: 'Operational Notes & Specs',
            children: [
              _buildMobileField(
                controller: _notesCtrl,
                label: 'Internal Facility Remarks',
                hintText: 'e.g. FM2 laser-screed flooring, 12m clear height, 24/7 dedicated power feeder...',
                icon: Icons.notes_rounded,
                maxLines: 3,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Mobile Sticky Bottom Action Bar
  // -------------------------------------------------------------
  Widget _buildMobileStickyBottomBar(bool isEditing, int safeStep) {
    final isLastStep = safeStep == _totalSteps - 1;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom > 0 ? MediaQuery.of(context).padding.bottom + 4 : 14),
      decoration: BoxDecoration(
        color: VistarTokens.getBg2(context),
        border: Border(top: BorderSide(color: VistarTokens.getLine(context), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            offset: const Offset(0, -3),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          if (safeStep > 0) ...[
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => _goToStep(safeStep - 1),
                  icon: Icon(Icons.arrow_back_rounded, size: 16, color: VistarTokens.getText(context)),
                  label: Text('Back', style: VistarTokens.body(fontWeight: FontWeight.w700, color: VistarTokens.getText(context))),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: VistarTokens.getLine(context)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(VistarTokens.rSm)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        if (isLastStep) {
                          _submitForm();
                        } else {
                          if (_validateStep(safeStep)) {
                            _goToStep(safeStep + 1);
                          }
                        }
                      },
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                      )
                    : Icon(isLastStep ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                label: Text(
                  _isSubmitting
                      ? 'Saving...'
                      : (isLastStep ? (isEditing ? 'Save Changes' : 'Register to Bank') : 'Continue to Step ${safeStep + 2}'),
                  style: VistarTokens.body(fontWeight: FontWeight.w800, fontSize: 14.5, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: VistarTokens.pink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(VistarTokens.rSm)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Step Navigation & Validation Helpers
  // -------------------------------------------------------------
  void _goToStep(int step) {
    HapticFeedback.lightImpact();
    final clamped = step.clamp(0, _totalSteps - 1);
    setState(() => _currentStep = clamped);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        clamped,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateStep(int step) {
    if (step == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        _showToast('Please enter Warehouse Facility Title', isError: true);
        return false;
      }
      if (_addressCtrl.text.trim().length < 5) {
        _showToast('Please enter detailed physical address', isError: true);
        return false;
      }
      if (_googleLocationCtrl.text.trim().isEmpty) {
        _showToast('Please enter Google Location or GPS coordinates', isError: true);
        return false;
      }
    } else if (step == 1) {
      if (_photos.length < 6) {
        _showToast('Please add at least 6 photos (${_photos.length}/6 added)', isError: true);
        return false;
      }
    } else if (step == 2) {
      final total = double.tryParse(_totalSizeCtrl.text);
      if (total == null || total <= 0) {
        _showToast('Please enter valid Total Warehouse Size', isError: true);
        return false;
      }
      final avail = double.tryParse(_availableSpaceCtrl.text);
      if (avail == null || avail < 0 || avail > total) {
        _showToast('Available space must be between 0 and total size', isError: true);
        return false;
      }
    }
    return true;
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? VistarTokens.bad : VistarTokens.ok,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // -------------------------------------------------------------
  // Reusable Mobile Component Builders
  // -------------------------------------------------------------
  Widget _buildStepHeader({required int stepNumber, required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: VistarTokens.pink,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'STEP $stepNumber',
                style: VistarTokens.body(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: VistarTokens.display(fontSize: 18, fontWeight: FontWeight.w800, color: VistarTokens.getText(context)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: VistarTokens.body(fontSize: 12.5, color: VistarTokens.getText3(context))),
      ],
    );
  }

  Widget _buildMobileInputCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VistarTokens.getSurface(context),
        borderRadius: BorderRadius.circular(VistarTokens.rMd),
        border: Border.all(color: VistarTokens.getLine(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: VistarTokens.body(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: VistarTokens.pink,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildMobileField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VistarTokens.body(fontSize: 12, fontWeight: FontWeight.w700, color: VistarTokens.getText2(context)),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: VistarTokens.body(fontSize: 13.5, color: VistarTokens.getText(context), fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: VistarTokens.body(fontSize: 12.5, color: VistarTokens.getText3(context)),
            filled: true,
            fillColor: VistarTokens.getSurface2(context),
            prefixIcon: icon != null ? Icon(icon, size: 18, color: VistarTokens.pink) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: BorderSide(color: VistarTokens.getLine(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.pink, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.bad),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.bad, width: 1.5),
            ),
          ),
          validator: validator,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VistarTokens.body(fontSize: 12, fontWeight: FontWeight.w700, color: VistarTokens.getText2(context)),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: VistarTokens.getSurface2(context),
          style: VistarTokens.body(color: VistarTokens.getText(context), fontSize: 13.5, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: VistarTokens.getSurface2(context),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: BorderSide(color: VistarTokens.getLine(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              borderSide: const BorderSide(color: VistarTokens.pink, width: 1.5),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildMobileToggleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required bool value,
    required void Function(bool) onChanged,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(!value);
      },
      borderRadius: BorderRadius.circular(VistarTokens.rSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (value ? activeColor : VistarTokens.getText3(context)).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: value ? activeColor : VistarTokens.getText3(context)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: VistarTokens.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VistarTokens.getText(context),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: VistarTokens.body(fontSize: 11, color: VistarTokens.getText3(context)),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: activeColor,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                onChanged(v);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(String url) {
    if (url.startsWith('data:image')) {
      try {
        final commaIdx = url.indexOf(',');
        if (commaIdx != -1) {
          final b64 = url.substring(commaIdx + 1);
          final bytes = base64Decode(b64);
          return Image.memory(bytes, fit: BoxFit.cover);
        }
      } catch (_) {}
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(color: VistarTokens.getSurface2(context)),
      errorWidget: (context, url, error) => Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: VistarTokens.getSurface2(context),
          child: Icon(Icons.broken_image, size: 24, color: VistarTokens.getText3(context)),
        ),
      ),
    );
  }

  Future<void> _pickAndUploadLocalPhotos() async {
    final prov = context.read<WarehouseProvider>();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      if (mounted) setState(() => _isUploadingPhotos = true);

      final urls = await prov.uploadPhotos(result.files);

      if (mounted) {
        setState(() {
          _photos.addAll(urls);
          _isUploadingPhotos = false;
        });

        _showToast('${urls.length} photo(s) added successfully! (${_photos.length}/6)');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingPhotos = false);
        _showToast('Failed to add photos: $e', isError: true);
      }
    }
  }

  void _addPhotoUrl() {
    final url = _newPhotoUrlCtrl.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _photos.add(url);
        _newPhotoUrlCtrl.clear();
      });
      _showToast('Photo URL added! (${_photos.length}/6)');
    }
  }

  void _fillSamplePhotos() {
    setState(() {
      for (final url in _sampleDefaultWarehousePhotos) {
        if (!_photos.contains(url)) {
          _photos.add(url);
        }
      }
    });
    _showToast('6 Sample Photos loaded! Total: ${_photos.length}');
  }

  Future<void> _submitForm() async {
    if (!_validateStep(0) || !_validateStep(1) || !_validateStep(2)) return;

    setState(() => _isSubmitting = true);

    try {
      final wh = WarehouseModel(
        id: widget.existingWarehouse?.id,
        code: _codeCtrl.text.trim().isNotEmpty ? _codeCtrl.text.trim() : 'WH-${DateTime.now().millisecondsSinceEpoch % 10000}',
        name: _nameCtrl.text.trim(),
        zone: IndiaGeoData.toDbZone(_selectedZone),
        state: _selectedState,
        district: _selectedDistrict,
        detailedAddress: _addressCtrl.text.trim(),
        googleLocation: _googleLocationCtrl.text.trim(),
        photos: _photos.asMap().entries.map((e) => WarehousePhotoModel(url: e.value, isCover: e.key == 0, orderIndex: e.key)).toList(),
        totalSize: double.parse(_totalSizeCtrl.text),
        availableSpace: double.parse(_availableSpaceCtrl.text),
        ownerName: _ownerNameCtrl.text.trim(),
        ownerContact: _ownerContactCtrl.text.trim(),
        brokerName: _brokerNameCtrl.text.trim().isNotEmpty ? _brokerNameCtrl.text.trim() : null,
        brokerContact: _brokerContactCtrl.text.trim().isNotEmpty ? _brokerContactCtrl.text.trim() : null,
        fireNoc: _fireNoc,
        craneAvailable: _craneAvailable,
        craneCapacityTons: _craneCapacityCtrl.text.isNotEmpty ? double.tryParse(_craneCapacityCtrl.text) : null,
        suitableForCrane: _suitableForCrane,
        noOfShutters: int.tryParse(_shuttersCtrl.text) ?? 0,
        noOfDocks: int.tryParse(_docksCtrl.text) ?? 0,
        noOfDockLevelers: int.tryParse(_dockLevelersCtrl.text) ?? 0,
        floorLoadCapacity: _floorLoadCtrl.text.isNotEmpty ? double.tryParse(_floorLoadCtrl.text) : null,
        officeSetupAvailable: _officeSetupAvailable,
        officeAreaSqFt: _officeAreaCtrl.text.isNotEmpty ? double.tryParse(_officeAreaCtrl.text) : null,
        notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
      );

      final prov = context.read<WarehouseProvider>();
      if (widget.existingWarehouse != null) {
        await prov.updateWarehouse(widget.existingWarehouse!.id!, wh);
      } else {
        await prov.createWarehouse(wh);
      }

      if (mounted) {
        _showToast(widget.existingWarehouse != null ? 'Warehouse updated successfully!' : 'Warehouse registered successfully!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        _showToast('Error: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
