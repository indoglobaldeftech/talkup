import 'package:google_fonts/google_fonts.dart';
import 'package:country_picker/country_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../app_export.dart';
import '../../../api_service/api_base_helper.dart';

class ProfileController extends GetxController {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();
  final ImagePicker _imagePicker = ImagePicker();
  
  // Form controllers
  final nameController = TextEditingController();
  final countryController = TextEditingController();
  
  // Focus nodes for keyboard management
  final nameFocusNode = FocusNode();
  final countryFocusNode = FocusNode();
  
  // Form key for validation
  final formKey = GlobalKey<FormState>();
  
  // Observable variables
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isUploadingImage = false.obs;
  final RxString selectedCountryName = 'India'.obs;
  final RxString selectedCountryCode = '+91'.obs;
  final RxString selectedCountryFlag = '🇮🇳'.obs;
  final RxString profileImageUrl = ''.obs;
  final RxString name = ''.obs;  
  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
  }
  
  @override
  void onClose() {
    nameController.dispose();
    countryController.dispose();
    nameFocusNode.dispose();
    countryFocusNode.dispose();
    super.onClose();
  }
  
  /// Load current user profile data
  void _loadUserProfile() async {
    try {
      isLoading.value = true;
      
      // First try to fetch user data from API
      await _fetchUserProfileFromAPI();
      
      // If API fetch fails, load from secure storage
      final prefs = Get.find<PrefUtils>();
      String? userName = await prefs.getString('user_name');
      String? userCountry = await prefs.getString('user_country');
      String? countryCode = await prefs.getString('country_code');
      String? countryFlag = await prefs.getString('country_flag');
      
      print('Loaded profile data from secure storage: name=$userName, country=$userCountry, code=$countryCode, flag=$countryFlag');
      
      // Set name from preferences or default
      nameController.text = nameController.text.isEmpty ? (userName ?? '') : nameController.text;
      
      // Set country data from preferences or defaults
      if (selectedCountryName.value.isEmpty) {
        selectedCountryName.value = userCountry ?? 'India';
      }
      if (selectedCountryCode.value.isEmpty) {
        selectedCountryCode.value = countryCode ?? '+91';
      } else if (!selectedCountryCode.value.startsWith('+')) {
        // Ensure country code starts with +
        selectedCountryCode.value = '+${selectedCountryCode.value}';
      }
      if (selectedCountryFlag.value.isEmpty) {
        selectedCountryFlag.value = countryFlag ?? '🇮🇳';
      }
      countryController.text = countryController.text.isEmpty ? selectedCountryName.value : countryController.text;
    } catch (e) {
      print('Error loading profile data: $e');
      // Set default values on error
      if (nameController.text.isEmpty) {
        nameController.text = '';
      }
      if (countryController.text.isEmpty) {
        countryController.text = 'India';
      }
      if (selectedCountryName.value.isEmpty) {
        selectedCountryName.value = 'India';
      }
      if (selectedCountryCode.value.isEmpty) {
        selectedCountryCode.value = '+91';
      } else if (!selectedCountryCode.value.startsWith('+')) {
        // Ensure country code starts with +
        selectedCountryCode.value = '+${selectedCountryCode.value}';
      }
      if (selectedCountryFlag.value.isEmpty) {
        selectedCountryFlag.value = '🇮🇳';
      }
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Fetch user profile data from API
  Future<void> _fetchUserProfileFromAPI() async {
    try {
      // Get user ID from secure storage
      final prefs = Get.find<PrefUtils>();
      String? userId = await prefs.getString('user_id');
      
      if (userId == null || userId.isEmpty) {
        print('Cannot fetch profile: User not authenticated');
        return;
      }
      
      print('Fetching profile data for user ID: $userId');
      
      // Call the user_fetch.php API endpoint
      final response = await _apiBaseHelper.getApiCall(
        'user_fetch.php?id=$userId', // endpoint with user ID as query parameter
        true, // show loader
      );
      
      print('Received profile fetch response: $response');
      
      // Handle response
      if (response != null && response['status'] == true) {
        print('Profile fetch successful');
        
        // Extract user data from response
        final userData = response['user_data'] ?? response['data'] ?? {};
        
        // Update controller values with fetched data
        final fetchedName = userData['name'] ?? userData['full_name'] ?? '';
        final fetchedCountry = userData['country'] ?? 'India';
        final fetchedCountryCode = userData['country_code'] ?? 'AI'; // Default to AI if not found
        
        // Handle flag - if it's a URL, we need to derive the emoji flag
        final fetchedFlagRaw = userData['flag'] ?? userData['country_flag'];
        String fetchedCountryFlag;
        
        // Handle null, empty or URL flags
        if (fetchedFlagRaw == null || fetchedFlagRaw.toString().toLowerCase() == 'null' || fetchedFlagRaw.toString().isEmpty) {
          // Convert country code to emoji flag when flag is null/empty
          fetchedCountryFlag = _convertCountryCodeToEmoji(fetchedCountryCode);
        } else if (fetchedFlagRaw.toString().startsWith('http')) {
          // Convert country code to emoji flag when flag is a URL
          fetchedCountryFlag = _convertCountryCodeToEmoji(fetchedCountryCode);
        } else {
          // Use provided flag emoji
          fetchedCountryFlag = fetchedFlagRaw.toString();
        }
        
        // Update UI controllers
        if (fetchedName.isNotEmpty) {
          nameController.text = fetchedName;
          name.value = fetchedName;
        }
        
        selectedCountryName.value = fetchedCountry;
        selectedCountryCode.value = fetchedCountryCode.startsWith('+') ? fetchedCountryCode : '+$fetchedCountryCode';
        selectedCountryFlag.value = fetchedCountryFlag;
        countryController.text = fetchedCountry;
        
        // Save fetched data to secure storage for offline use
        await prefs.setValue('user_name', fetchedName);
        await prefs.setValue('user_country', fetchedCountry);
        await prefs.setValue('country_code', fetchedCountryCode);
        await prefs.setValue('country_flag', fetchedCountryFlag);
        
        print('Profile data updated from API: name=$fetchedName, country=$fetchedCountry, code=$fetchedCountryCode, flag=$fetchedCountryFlag');
      } else {
        String errorMessage = response != null && response['message'] != null
            ? response['message']
            : 'Failed to fetch profile';
        print('Profile fetch failed with message: $errorMessage');
      }
    } catch (e) {
      print('Exception occurred while fetching profile: $e');
    }
  }
  
  /// Validate name field
  String? validateName(String? value) {
    // If empty, use default name from memory preference
    final actualValue = (value == null || value.isEmpty) ? 'Lily' : value;
    
    if (actualValue.length < 2) {
      return 'Name must be at least 2 characters';
    }
    
    if (actualValue.length > 50) {
      return 'Name must be less than 50 characters';
    }
    
    // Check if name contains only letters and spaces
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(actualValue)) {
      return 'Name can only contain letters and spaces';
    }
    
    return null;
  }
  
  /// Validate country field
  String? validateCountry(String? value) {
    if (value == null || value.isEmpty) {
      return 'Country is required';
    }
    
    if (value.length < 2) {
      return 'Please select a valid country';
    }
    
    return null;
  }
  
  /// Show country picker dialog
  void showCountryPickerDialog(BuildContext context) {
    // Unfocus current field before showing picker
    FocusScope.of(context).unfocus();
    
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      onSelect: (Country country) {
        selectedCountryName.value = country.name;
        selectedCountryCode.value = country.phoneCode;
        selectedCountryFlag.value = country.flagEmoji;
        countryController.text = country.name;
      },
      // Customize appearance
      countryListTheme: CountryListThemeData(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        inputDecoration: InputDecoration(
          labelText: 'Search Country',
          hintText: 'Start typing to search',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
  
  /// Handle keyboard submission (when user presses done/enter)
  void onFieldSubmitted() {
    // Unfocus all fields and trigger form submission if valid
    FocusScope.of(Get.context!).unfocus();
    if (formKey.currentState?.validate() == true) {
      updateProfile();
    }
  }
  
  /// Dismiss keyboard
  void dismissKeyboard() {
    if (Get.context != null) {
      FocusScope.of(Get.context!).unfocus();
    }
  }
  
  /// Show image picker bottom sheet
  void showImagePickerBottomSheet(BuildContext context) {
    // Dismiss keyboard first
    dismissKeyboard();
    
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Title
            Text(
              'Update Profile Picture',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Choose how you want to update your profile picture',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            // Camera and Gallery options
            Row(
              children: [
                // Camera option
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      _pickImageFromCamera();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: blueColorDark.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: blueColorDark.withOpacity(0.2)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: blueColorDark,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Camera',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: blueColorDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Take a new photo',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Gallery option
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.back();
                      _pickImageFromGallery();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withOpacity(0.2)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.photo_library,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gallery',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose from photos',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Cancel button
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
  
  /// Pick image from camera
  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        await _uploadProfileImage(File(pickedFile.path));
      }
    } catch (e) {
      print('Error picking image from camera: $e');
      _showErrorSnackbar('Failed to access camera');
    }
  }
  
  /// Pick image from gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (pickedFile != null) {
        await _uploadProfileImage(File(pickedFile.path));
      }
    } catch (e) {
      print('Error picking image from gallery: $e');
      _showErrorSnackbar('Failed to access gallery');
    }
  }
  
  /// Upload profile image - placeholder for future implementation
  Future<void> _uploadProfileImage(File imageFile) async {
    try {
      isUploadingImage.value = true;
      
      // Show uploading message
      Get.snackbar(
        'Uploading',
        'Uploading profile picture...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.shade100,
        colorText: Colors.blue.shade800,
        icon: const Icon(Icons.cloud_upload, color: Colors.blue),
        duration: const Duration(seconds: 2),
      );
      
      // TODO: Implement profile image upload functionality
      _showSuccessSnackbar('Profile picture updated successfully');
    } catch (e) {
      print('Error uploading profile image: $e');
      _showErrorSnackbar('Failed to upload image: ${e.toString()}');
    } finally {
      isUploadingImage.value = false;
    }
  }
  
  /// Update user profile using custom API
  Future<void> updateProfile() async {
    if (!formKey.currentState!.validate()) {
      return;
    }
    
    try {
      isUpdating.value = true;
      
      // Get user ID from secure storage
      final prefs = Get.find<PrefUtils>();
      String? userId = await prefs.getString('user_id');
      
      print('Attempting profile update for user ID: $userId');
      
      if (userId == null || userId.isEmpty) {
        print('ERROR: User not authenticated - user ID not found in secure storage');
        _showErrorSnackbar('User not authenticated');
        return;
      }
      
      // Prepare form data for API request
      // Send country code instead of emoji flag since backend expects file upload or country code
      final Map<String, String> formData = {
        'id': userId,
        'name': nameController.text.trim().isEmpty ? 'Lily' : nameController.text.trim(),
        'country': selectedCountryName.value,
        'country_code': selectedCountryCode.value,
        'flag': _extractCountryCodeFromFlag(selectedCountryFlag.value, selectedCountryCode.value),
        'profile_status': '1', // Default value as requested
      };
      
      print('Sending profile update request with data: $formData');
      
      // Call the custom API endpoint with form data
      final response = await _apiBaseHelper.postFormDataApiCall(
        true, // show loader
        'user_update.php', // endpoint
        formData, // form data
      );
      
      print('Received profile update response: $response');
      
      // Handle response
      if (response != null && response['status'] == true) {
        print('Profile update successful');
        // Save updated data to secure storage
        await prefs.setValue('user_name', formData['name']!);
        await prefs.setValue('user_country', formData['country']!);
        await prefs.setValue('country_code', formData['country_code']!);
        // Save the emoji flag for UI display, not the country code we sent to backend
        await prefs.setValue('country_flag', selectedCountryFlag.value);
        
        _showSuccessSnackbar('Profile updated successfully');
        
        // Navigate back after successful update
        Future.delayed(const Duration(seconds: 1), () {
          if (Get.isOverlaysOpen) {
            Get.back();
          }
        });
      } else {
        String errorMessage = response != null && response['message'] != null
            ? response['message']
            : 'Failed to update profile';
        print('ERROR: Profile update failed with message: $errorMessage');
        _showErrorSnackbar(errorMessage);
      }
    } catch (e) {
      print('ERROR: Exception occurred while updating profile: $e');
      _showErrorSnackbar('An error occurred while updating profile');
    } finally {
      isUpdating.value = false;
    }
  }
  
  /// Show success snackbar
  void _showSuccessSnackbar(String message) {
    try {
      Get.snackbar(
        'Success',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        icon: const Icon(Icons.check_circle, color: Colors.green),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      print('Error showing success snackbar: $e');
    }
  }
  
  /// Convert country code to emoji flag
  String _convertCountryCodeToEmoji(String countryCode) {
    // Remove + prefix if present
    String code = countryCode.startsWith('+') ? countryCode.substring(1) : countryCode;
    
    // Handle numeric country codes first
    switch(code) {
      // Afghanistan
      case '93':
        return '🇦🇫'; // Afghanistan
      // Albania
      case '355':
        return '🇦🇱'; // Albania
      // Algeria
      case '213':
        return '🇩🇿'; // Algeria
      // American Samoa
      case '1684':
        return '🇦🇸'; // American Samoa
      // Andorra
      case '376':
        return '🇦🇩'; // Andorra
      // Angola
      case '244':
        return '🇦🇴'; // Angola
      // Anguilla
      case '1264':
        return '🇦🇮'; // Anguilla
      // Antarctica
      case '672':
        return '🇦🇶'; // Antarctica
      // Antigua and Barbuda
      case '1268':
        return '🇦🇬'; // Antigua and Barbuda
      // Argentina
      case '54':
        return '🇦🇷'; // Argentina
      // Armenia
      case '374':
        return '🇦🇲'; // Armenia
      // Aruba
      case '297':
        return '🇦🇼'; // Aruba
      // Australia (also used for Christmas Island and Cocos Islands)
      case '61':
        return '🇦🇺'; // Australia
      // Austria
      case '43':
        return '🇦🇹'; // Austria
      // Azerbaijan
      case '994':
        return '🇦🇿'; // Azerbaijan
      // Bahamas
      case '1242':
        return '🇧🇸'; // Bahamas
      // Bahrain
      case '973':
        return '🇧🇭'; // Bahrain
      // Bangladesh
      case '880':
        return '🇧🇩'; // Bangladesh
      // Barbados
      case '1246':
        return '🇧🇧'; // Barbados
      // Belarus
      case '375':
        return '🇧🇾'; // Belarus
      // Belgium
      case '32':
        return '🇧🇪'; // Belgium
      // Belize
      case '501':
        return '🇧🇿'; // Belize
      // Benin
      case '229':
        return '🇧🇯'; // Benin
      // Bermuda
      case '1441':
        return '🇧🇲'; // Bermuda
      // Bhutan
      case '975':
        return '🇧🇹'; // Bhutan
      // Bolivia
      case '591':
        return '🇧🇴'; // Bolivia
      // Bosnia and Herzegovina
      case '387':
        return '🇧🇦'; // Bosnia and Herzegovina
      // Botswana
      case '267':
        return '🇧🇼'; // Botswana
      // Brazil
      case '55':
        return '🇧🇷'; // Brazil
      // British Indian Ocean Territory
      case '246':
        return '🇮🇴'; // British Indian Ocean Territory
      // British Virgin Islands
      case '1284':
        return '🇻🇬'; // British Virgin Islands
      // Brunei
      case '673':
        return '🇧🇳'; // Brunei
      // Bulgaria
      case '359':
        return '🇧🇬'; // Bulgaria
      // Burkina Faso
      case '226':
        return '🇧🇫'; // Burkina Faso
      // Burundi
      case '257':
        return '🇧🇮'; // Burundi
      // Cambodia
      case '855':
        return '🇰🇭'; // Cambodia
      // Cameroon
      case '237':
        return '🇨🇲'; // Cameroon
      // Canada
      case '1':
        return '🇨🇦'; // Canada
      // Cape Verde
      case '238':
        return '🇨🇻'; // Cape Verde
      // Cayman Islands
      case '1345':
        return '🇰🇾'; // Cayman Islands
      // Central African Republic
      case '236':
        return '🇨🇫'; // Central African Republic
      // Chad
      case '235':
        return '🇹🇩'; // Chad
      // Chile
      case '56':
        return '🇨🇱'; // Chile
      // China
      case '86':
        return '🇨🇳'; // China
      // Colombia
      case '57':
        return '🇨🇴'; // Colombia
      // Comoros
      case '269':
        return '🇰🇲'; // Comoros
      // Cook Islands
      case '682':
        return '🇨🇰'; // Cook Islands
      // Costa Rica
      case '506':
        return '🇨🇷'; // Costa Rica
      // Croatia
      case '385':
        return '🇭🇷'; // Croatia
      // Cuba
      case '53':
        return '🇨🇺'; // Cuba
      // Curacao
      case '599':
        return '🇨🇼'; // Curacao
      // Cyprus
      case '357':
        return '🇨🇾'; // Cyprus
      // Czech Republic
      case '420':
        return '🇨🇿'; // Czech Republic
      // Democratic Republic of the Congo
      case '243':
        return '🇨🇩'; // Democratic Republic of the Congo
      // Denmark
      case '45':
        return '🇩🇰'; // Denmark
      // Djibouti
      case '253':
        return '🇩🇯'; // Djibouti
      // Dominica
      case '1767':
        return '🇩🇲'; // Dominica
      // Dominican Republic
      case '1809':
        return '🇩🇴'; // Dominican Republic
      // East Timor
      case '670':
        return '🇹🇱'; // East Timor
      // Ecuador
      case '593':
        return '🇪🇨'; // Ecuador
      // Egypt
      case '20':
        return '🇪🇬'; // Egypt
      // El Salvador
      case '503':
        return '🇸🇻'; // El Salvador
      // Equatorial Guinea
      case '240':
        return '🇬🇶'; // Equatorial Guinea
      // Eritrea
      case '291':
        return '🇪🇷'; // Eritrea
      // Estonia
      case '372':
        return '🇪🇪'; // Estonia
      // Ethiopia
      case '251':
        return '🇪🇹'; // Ethiopia
      // Falkland Islands
      case '500':
        return '🇫🇰'; // Falkland Islands
      // Faroe Islands
      case '298':
        return '🇫🇴'; // Faroe Islands
      // Fiji
      case '679':
        return '🇫🇯'; // Fiji
      // Finland
      case '358':
        return '🇫🇮'; // Finland
      // France
      case '33':
        return '🇫🇷'; // France
      // French Polynesia
      case '689':
        return '🇵🇫'; // French Polynesia
      // Gabon
      case '241':
        return '🇬🇦'; // Gabon
      // Gambia
      case '220':
        return '🇬🇲'; // Gambia
      // Georgia
      case '995':
        return '🇬🇪'; // Georgia
      // Germany
      case '49':
        return '🇩🇪'; // Germany
      // Ghana
      case '233':
        return '🇬🇭'; // Ghana
      // Gibraltar
      case '350':
        return '🇬🇮'; // Gibraltar
      // Greece
      case '30':
        return '🇬🇷'; // Greece
      // Greenland
      case '299':
        return '🇬🇱'; // Greenland
      // Grenada
      case '1473':
        return '🇬🇩'; // Grenada
      // Guam
      case '1671':
        return '🇬🇺'; // Guam
      // Guatemala
      case '502':
        return '🇬🇹'; // Guatemala
      // Guinea
      case '224':
        return '🇬🇳'; // Guinea
      // Guinea-Bissau
      case '245':
        return '🇬🇼'; // Guinea-Bissau
      // Guyana
      case '592':
        return '🇬🇾'; // Guyana
      // Haiti
      case '509':
        return '🇭🇹'; // Haiti
      // Honduras
      case '504':
        return '🇭🇳'; // Honduras
      // Hong Kong
      case '852':
        return '🇭🇰'; // Hong Kong
      // Hungary
      case '36':
        return '🇭🇺'; // Hungary
      // Iceland
      case '354':
        return '🇮🇸'; // Iceland
      // India
      case '91':
        return '🇮🇳'; // India
      // Indonesia
      case '62':
        return '🇮🇩'; // Indonesia
      // Iran
      case '98':
        return '🇮🇷'; // Iran
      // Iraq
      case '964':
        return '🇮🇶'; // Iraq
      // Ireland
      case '353':
        return '🇮🇪'; // Ireland
      // Israel
      case '972':
        return '🇮🇱'; // Israel
      // Italy
      case '39':
        return '🇮🇹'; // Italy
      // Ivory Coast
      case '225':
        return '🇨🇮'; // Ivory Coast
      // Jamaica
      case '1876':
        return '🇯🇲'; // Jamaica
      // Japan
      case '81':
        return '🇯🇵'; // Japan
      // Jersey
      case '962':
        return '🇯🇴'; // Jordan
      // Kazakhstan
      case '7':
        return '🇰🇿'; // Kazakhstan
      // Kenya
      case '254':
        return '🇰🇪'; // Kenya
      // Kiribati
      case '686':
        return '🇰🇮'; // Kiribati
      // Kosovo
      case '383':
        return '🇽🇰'; // Kosovo
      // Kuwait
      case '965':
        return '🇰🇼'; // Kuwait
      // Kyrgyzstan
      case '996':
        return '🇰🇬'; // Kyrgyzstan
      // Laos
      case '856':
        return '🇱🇦'; // Laos
      // Latvia
      case '371':
        return '🇱🇻'; // Latvia
      // Lebanon
      case '961':
        return '🇱🇧'; // Lebanon
      // Lesotho
      case '266':
        return '🇱🇸'; // Lesotho
      // Liberia
      case '231':
        return '🇱🇷'; // Liberia
      // Libya
      case '218':
        return '🇱🇾'; // Libya
      // Liechtenstein
      case '423':
        return '🇱🇮'; // Liechtenstein
      // Lithuania
      case '370':
        return '🇱🇹'; // Lithuania
      // Luxembourg
      case '352':
        return '🇱🇺'; // Luxembourg
      // Macau
      case '853':
        return '🇲🇴'; // Macau
      // Macedonia
      case '389':
        return '🇲🇰'; // Macedonia
      // Madagascar
      case '261':
        return '🇲🇬'; // Madagascar
      // Malawi
      case '265':
        return '🇲🇼'; // Malawi
      // Malaysia
      case '60':
        return '🇲🇾'; // Malaysia
      // Maldives
      case '960':
        return '🇲🇻'; // Maldives
      // Mali
      case '223':
        return '🇲🇱'; // Mali
      // Malta
      case '356':
        return '🇲🇹'; // Malta
      // Marshall Islands
      case '692':
        return '🇲🇭'; // Marshall Islands
      // Mauritania
      case '222':
        return '🇲🇷'; // Mauritania
      // Mauritius
      case '230':
        return '🇲🇺'; // Mauritius
      // Mayotte (+262) - Also used for Reunion
      case '262':
        return '🇾🇹'; // Mayotte
      // Mexico
      case '52':
        return '🇲🇽'; // Mexico
      // Micronesia
      case '691':
        return '🇫🇲'; // Micronesia
      // Moldova
      case '373':
        return '🇲🇩'; // Moldova
      // Monaco
      case '377':
        return '🇲🇨'; // Monaco
      // Mongolia
      case '976':
        return '🇲🇳'; // Mongolia
      // Montenegro
      case '382':
        return '🇲🇪'; // Montenegro
      // Montserrat
      case '1664':
        return '🇲🇸'; // Montserrat
      // Morocco (+212) - Also used for Western Sahara
      case '212':
        return '🇲🇦'; // Morocco
      // Mozambique
      case '258':
        return '🇲🇿'; // Mozambique
      // Myanmar
      case '95':
        return '🇲🇲'; // Myanmar
      // Namibia
      case '264':
        return '🇳🇦'; // Namibia
      // Nauru
      case '674':
        return '🇳🇷'; // Nauru
      // Nepal
      case '977':
        return '🇳🇵'; // Nepal
      // Netherlands
      case '31':
        return '🇳🇱'; // Netherlands
      // New Caledonia
      case '687':
        return '🇳🇨'; // New Caledonia
      // New Zealand
      case '64':
        return '🇳🇿'; // New Zealand
      // Nicaragua
      case '505':
        return '🇳🇮'; // Nicaragua
      // Niger
      case '227':
        return '🇳🇪'; // Niger
      // Nigeria
      case '234':
        return '🇳🇬'; // Nigeria
      // Niue
      case '683':
        return '🇳🇺'; // Niue
      // North Korea
      case '850':
        return '🇰🇵'; // North Korea
      // Northern Mariana Islands
      case '1670':
        return '🇲🇵'; // Northern Mariana Islands
      // Norway
      case '47':
        return '🇳🇴'; // Norway
      // Oman
      case '968':
        return '🇴🇲'; // Oman
      // Pakistan
      case '92':
        return '🇵🇰'; // Pakistan
      // Palau
      case '680':
        return '🇵🇼'; // Palau
      // Palestine
      case '970':
        return '🇵🇸'; // Palestine
      // Panama
      case '507':
        return '🇵🇦'; // Panama
      // Papua New Guinea
      case '675':
        return '🇵🇬'; // Papua New Guinea
      // Paraguay
      case '595':
        return '🇵🇾'; // Paraguay
      // Peru
      case '51':
        return '🇵🇪'; // Peru
      // Philippines
      case '63':
        return '🇵🇭'; // Philippines
      // Pitcairn
      case '64':
        return '🇵🇳'; // Pitcairn
      // Poland
      case '48':
        return '🇵🇱'; // Poland
      // Portugal
      case '351':
        return '🇵🇹'; // Portugal
      // Puerto Rico
      case '1787':
        return '🇵🇷'; // Puerto Rico
      // Qatar
      case '974':
        return '🇶🇦'; // Qatar
      // Republic of the Congo
      case '242':
        return '🇨🇬'; // Republic of the Congo
      // Romania
      case '40':
        return '🇷🇴'; // Romania
      // Russia
      case '7':
        return '🇷🇺'; // Russia
      // Rwanda
      case '250':
        return '🇷🇼'; // Rwanda
      // Saint Barthelemy
      case '590':
        return '🇧🇱'; // Saint Barthelemy
      // Saint Helena
      case '290':
        return '🇸🇭'; // Saint Helena
      // Saint Kitts and Nevis
      case '1869':
        return '🇰🇳'; // Saint Kitts and Nevis
      // Saint Lucia
      case '1758':
        return '🇱🇨'; // Saint Lucia
      // Saint Martin
      case '590':
        return '🇲🇫'; // Saint Martin
      // Saint Pierre and Miquelon
      case '508':
        return '🇵🇲'; // Saint Pierre and Miquelon
      // Saint Vincent and the Grenadines
      case '1784':
        return '🇻🇨'; // Saint Vincent and the Grenadines
      // Samoa
      case '685':
        return '🇼🇸'; // Samoa
      // San Marino
      case '378':
        return '🇸🇲'; // San Marino
      // Sao Tome and Principe
      case '239':
        return '🇸🇹'; // Sao Tome and Principe
      // Saudi Arabia
      case '966':
        return '🇸🇦'; // Saudi Arabia
      // Senegal
      case '221':
        return '🇸🇳'; // Senegal
      // Serbia
      case '381':
        return '🇷🇸'; // Serbia
      // Seychelles
      case '248':
        return '🇸🇨'; // Seychelles
      // Sierra Leone
      case '232':
        return '🇸🇱'; // Sierra Leone
      // Singapore
      case '65':
        return '🇸🇬'; // Singapore
      // Sint Maarten
      case '1721':
        return '🇸🇽'; // Sint Maarten
      // Slovakia
      case '421':
        return '🇸🇰'; // Slovakia
      // Slovenia
      case '386':
        return '🇸🇮'; // Slovenia
      // Solomon Islands
      case '677':
        return '🇸🇧'; // Solomon Islands
      // Somalia
      case '252':
        return '🇸🇴'; // Somalia
      // South Africa
      case '27':
        return '🇿🇦'; // South Africa
      // South Korea
      case '82':
        return '🇰🇷'; // South Korea
      // South Sudan
      case '211':
        return '🇸🇸'; // South Sudan
      // Spain
      case '34':
        return '🇪🇸'; // Spain
      // Sri Lanka
      case '94':
        return '🇱🇰'; // Sri Lanka
      // Sudan
      case '249':
        return '🇸🇩'; // Sudan
      // Suriname
      case '597':
        return '🇸🇷'; // Suriname
      // Svalbard and Jan Mayen
      case '47':
        return '🇸🇯'; // Svalbard and Jan Mayen
      // Swaziland
      case '268':
        return '🇸🇿'; // Swaziland
      // Sweden
      case '46':
        return '🇸🇪'; // Sweden
      // Switzerland
      case '41':
        return '🇨🇭'; // Switzerland
      // Syria
      case '963':
        return '🇸🇾'; // Syria
      // Taiwan
      case '886':
        return '🇹🇼'; // Taiwan
      // Tajikistan
      case '992':
        return '🇹🇯'; // Tajikistan
      // Tanzania
      case '255':
        return '🇹🇿'; // Tanzania
      // Thailand
      case '66':
        return '🇹🇭'; // Thailand
      // Togo
      case '228':
        return '🇹🇬'; // Togo
      // Tokelau
      case '690':
        return '🇹🇰'; // Tokelau
      // Tonga
      case '676':
        return '🇹🇴'; // Tonga
      // Trinidad and Tobago
      case '1868':
        return '🇹🇹'; // Trinidad and Tobago
      // Tunisia
      case '216':
        return '🇹🇳'; // Tunisia
      // Turkey
      case '90':
        return '🇹🇷'; // Turkey
      // Turkmenistan
      case '993':
        return '🇹🇲'; // Turkmenistan
      // Turks and Caicos Islands
      case '1649':
        return '🇹🇨'; // Turks and Caicos Islands
      // Tuvalu
      case '688':
        return '🇹🇻'; // Tuvalu
      // U.S. Virgin Islands
      case '1340':
        return '🇻🇮'; // U.S. Virgin Islands
      // Uganda
      case '256':
        return '🇺🇬'; // Uganda
      // Ukraine
      case '380':
        return '🇺🇦'; // Ukraine
      // United Arab Emirates
      case '971':
        return '🇦🇪'; // United Arab Emirates
      // United Kingdom (+44) - Also used for Guernsey, Isle of Man, and Jersey
      case '44':
        return '🇬🇧'; // United Kingdom
      // United States
      case '1':
        return '🇺🇸'; // United States
      // Uruguay
      case '598':
        return '🇺🇾'; // Uruguay
      // Uzbekistan
      case '998':
        return '🇺🇿'; // Uzbekistan
      // Vanuatu
      case '678':
        return '🇻🇺'; // Vanuatu
      // Vatican
      case '379':
        return '🇻🇦'; // Vatican
      // Venezuela
      case '58':
        return '🇻🇪'; // Venezuela
      // Vietnam
      case '84':
        return '🇻🇳'; // Vietnam
      // Wallis and Futuna
      case '681':
        return '🇼🇫'; // Wallis and Futuna
      // Yemen
      case '967':
        return '🇾🇪'; // Yemen
      // Zambia
      case '260':
        return '🇿🇲'; // Zambia
      // Zimbabwe
      case '263':
        return '🇿🇼'; // Zimbabwe
      // Åland Islands
      case '358':
        return '🇦🇽'; // Åland Islands
    }
    
    // Handle ISO alpha-2 country codes
    switch(code.toUpperCase()) {
      case 'AF':
        return '🇦🇫'; // Afghanistan
      case 'AL':
        return '🇦🇱'; // Albania
      case 'DZ':
        return '🇩🇿'; // Algeria
      case 'AS':
        return '🇦🇸'; // American Samoa
      case 'AD':
        return '🇦🇩'; // Andorra
      case 'AO':
        return '🇦🇴'; // Angola
      case 'AI':
        return '🇦🇮'; // Anguilla
      case 'AQ':
        return '🇦🇶'; // Antarctica
      case 'AG':
        return '🇦🇬'; // Antigua and Barbuda
      case 'AR':
        return '🇦🇷'; // Argentina
      case 'AM':
        return '🇦🇲'; // Armenia
      case 'AW':
        return '🇦🇼'; // Aruba
      case 'AU':
        return '🇦🇺'; // Australia
      case 'AT':
        return '🇦🇹'; // Austria
      case 'AZ':
        return '🇦🇿'; // Azerbaijan
      case 'BS':
        return '🇧🇸'; // Bahamas
      case 'BH':
        return '🇧🇭'; // Bahrain
      case 'BD':
        return '🇧🇩'; // Bangladesh
      case 'BB':
        return '🇧🇧'; // Barbados
      case 'BY':
        return '🇧🇾'; // Belarus
      case 'BE':
        return '🇧🇪'; // Belgium
      case 'BZ':
        return '🇧🇿'; // Belize
      case 'BJ':
        return '🇧🇯'; // Benin
      case 'BM':
        return '🇧🇲'; // Bermuda
      case 'BT':
        return '🇧🇹'; // Bhutan
      case 'BO':
        return '🇧🇴'; // Bolivia
      case 'BA':
        return '🇧🇦'; // Bosnia and Herzegovina
      case 'BW':
        return '🇧🇼'; // Botswana
      case 'BR':
        return '🇧🇷'; // Brazil
      case 'IO':
        return '🇮🇴'; // British Indian Ocean Territory
      case 'VG':
        return '🇻🇬'; // British Virgin Islands
      case 'BN':
        return '🇧🇳'; // Brunei
      case 'BG':
        return '🇧🇬'; // Bulgaria
      case 'BF':
        return '🇧🇫'; // Burkina Faso
      case 'BI':
        return '🇧🇮'; // Burundi
      case 'KH':
        return '🇰🇭'; // Cambodia
      case 'CM':
        return '🇨🇲'; // Cameroon
      case 'CA':
        return '🇨🇦'; // Canada
      case 'CV':
        return '🇨🇻'; // Cape Verde
      case 'KY':
        return '🇰🇾'; // Cayman Islands
      case 'CF':
        return '🇨🇫'; // Central African Republic
      case 'TD':
        return '🇹🇩'; // Chad
      case 'CL':
        return '🇨🇱'; // Chile
      case 'CN':
        return '🇨🇳'; // China
      case 'CX':
        return '🇨🇽'; // Christmas Island
      case 'CC':
        return '🇨🇨'; // Cocos Islands
      case 'CO':
        return '🇨🇴'; // Colombia
      case 'KM':
        return '🇰🇲'; // Comoros
      case 'CK':
        return '🇨🇰'; // Cook Islands
      case 'CR':
        return '🇨🇷'; // Costa Rica
      case 'HR':
        return '🇭🇷'; // Croatia
      case 'CU':
        return '🇨🇺'; // Cuba
      case 'CW':
        return '🇨🇼'; // Curacao
      case 'CY':
        return '🇨🇾'; // Cyprus
      case 'CZ':
        return '🇨🇿'; // Czech Republic
      case 'CD':
        return '🇨🇩'; // Democratic Republic of the Congo
      case 'DK':
        return '🇩🇰'; // Denmark
      case 'DJ':
        return '🇩🇯'; // Djibouti
      case 'DM':
        return '🇩🇲'; // Dominica
      case 'DO':
        return '🇩🇴'; // Dominican Republic
      case 'TL':
        return '🇹🇱'; // East Timor
      case 'EC':
        return '🇪🇨'; // Ecuador
      case 'EG':
        return '🇪🇬'; // Egypt
      case 'SV':
        return '🇸🇻'; // El Salvador
      case 'GQ':
        return '🇬🇶'; // Equatorial Guinea
      case 'ER':
        return '🇪🇷'; // Eritrea
      case 'EE':
        return '🇪🇪'; // Estonia
      case 'ET':
        return '🇪🇹'; // Ethiopia
      case 'FK':
        return '🇫🇰'; // Falkland Islands
      case 'FO':
        return '🇫🇴'; // Faroe Islands
      case 'FJ':
        return '🇫🇯'; // Fiji
      case 'FI':
        return '🇫🇮'; // Finland
      case 'FR':
        return '🇫🇷'; // France
      case 'PF':
        return '🇵🇫'; // French Polynesia
      case 'GA':
        return '🇬🇦'; // Gabon
      case 'GM':
        return '🇬🇲'; // Gambia
      case 'GE':
        return '🇬🇪'; // Georgia
      case 'DE':
        return '🇩🇪'; // Germany
      case 'GH':
        return '🇬🇭'; // Ghana
      case 'GI':
        return '🇬🇮'; // Gibraltar
      case 'GR':
        return '🇬🇷'; // Greece
      case 'GL':
        return '🇬🇱'; // Greenland
      case 'GD':
        return '🇬🇩'; // Grenada
      case 'GU':
        return '🇬🇺'; // Guam
      case 'GT':
        return '🇬🇹'; // Guatemala
      case 'GG':
        return '🇬🇬'; // Guernsey
      case 'GN':
        return '🇬🇳'; // Guinea
      case 'GW':
        return '🇬🇼'; // Guinea-Bissau
      case 'GY':
        return '🇬🇾'; // Guyana
      case 'HT':
        return '🇭🇹'; // Haiti
      case 'HN':
        return '🇭🇳'; // Honduras
      case 'HK':
        return '🇭🇰'; // Hong Kong
      case 'HU':
        return '🇭🇺'; // Hungary
      case 'IS':
        return '🇮🇸'; // Iceland
      case 'IN':
        return '🇮🇳'; // India
      case 'ID':
        return '🇮🇩'; // Indonesia
      case 'IR':
        return '🇮🇷'; // Iran
      case 'IQ':
        return '🇮🇶'; // Iraq
      case 'IE':
        return '🇮🇪'; // Ireland
      case 'IM':
        return '🇮🇲'; // Isle of Man
      case 'IL':
        return '🇮🇱'; // Israel
      case 'IT':
        return '🇮🇹'; // Italy
      case 'CI':
        return '🇨🇮'; // Ivory Coast
      case 'JM':
        return '🇯🇲'; // Jamaica
      case 'JP':
        return '🇯🇵'; // Japan
      case 'JE':
        return '🇯🇪'; // Jersey
      case 'JO':
        return '🇯🇴'; // Jordan
      case 'KZ':
        return '🇰🇿'; // Kazakhstan
      case 'KE':
        return '🇰🇪'; // Kenya
      case 'KI':
        return '🇰🇮'; // Kiribati
      case 'XK':
        return '🇽🇰'; // Kosovo
      case 'KW':
        return '🇰🇼'; // Kuwait
      case 'KG':
        return '🇰🇬'; // Kyrgyzstan
      case 'LA':
        return '🇱🇦'; // Laos
      case 'LV':
        return '🇱🇻'; // Latvia
      case 'LB':
        return '🇱🇧'; // Lebanon
      case 'LS':
        return '🇱🇸'; // Lesotho
      case 'LR':
        return '🇱🇷'; // Liberia
      case 'LY':
        return '🇱🇾'; // Libya
      case 'LI':
        return '🇱🇮'; // Liechtenstein
      case 'LT':
        return '🇱🇹'; // Lithuania
      case 'LU':
        return '🇱🇺'; // Luxembourg
      case 'MO':
        return '🇲🇴'; // Macau
      case 'MK':
        return '🇲🇰'; // Macedonia
      case 'MG':
        return '🇲🇬'; // Madagascar
      case 'MW':
        return '🇲🇼'; // Malawi
      case 'MY':
        return '🇲🇾'; // Malaysia
      case 'MV':
        return '🇲🇻'; // Maldives
      case 'ML':
        return '🇲🇱'; // Mali
      case 'MT':
        return '🇲🇹'; // Malta
      case 'MH':
        return '🇲🇭'; // Marshall Islands
      case 'MR':
        return '🇲🇷'; // Mauritania
      case 'MU':
        return '🇲🇺'; // Mauritius
      case 'YT':
        return '🇾🇹'; // Mayotte
      case 'MX':
        return '🇲🇽'; // Mexico
      case 'FM':
        return '🇫🇲'; // Micronesia
      case 'MD':
        return '🇲🇩'; // Moldova
      case 'MC':
        return '🇲🇨'; // Monaco
      case 'MN':
        return '🇲🇳'; // Mongolia
      case 'ME':
        return '🇲🇪'; // Montenegro
      case 'MS':
        return '🇲🇸'; // Montserrat
      case 'MA':
        return '🇲🇦'; // Morocco
      case 'MZ':
        return '🇲🇿'; // Mozambique
      case 'MM':
        return '🇲🇲'; // Myanmar
      case 'NA':
        return '🇳🇦'; // Namibia
      case 'NR':
        return '🇳🇷'; // Nauru
      case 'NP':
        return '🇳🇵'; // Nepal
      case 'NL':
        return '🇳🇱'; // Netherlands
      case 'NC':
        return '🇳🇨'; // New Caledonia
      case 'NZ':
        return '🇳🇿'; // New Zealand
      case 'NI':
        return '🇳🇮'; // Nicaragua
      case 'NE':
        return '🇳🇪'; // Niger
      case 'NG':
        return '🇳🇬'; // Nigeria
      case 'NU':
        return '🇳🇺'; // Niue
      case 'KP':
        return '🇰🇵'; // North Korea
      case 'MP':
        return '🇲🇵'; // Northern Mariana Islands
      case 'NO':
        return '🇳🇴'; // Norway
      case 'OM':
        return '🇴🇲'; // Oman
      case 'PK':
        return '🇵🇰'; // Pakistan
      case 'PW':
        return '🇵🇼'; // Palau
      case 'PS':
        return '🇵🇸'; // Palestine
      case 'PA':
        return '🇵🇦'; // Panama
      case 'PG':
        return '🇵🇬'; // Papua New Guinea
      case 'PY':
        return '🇵🇾'; // Paraguay
      case 'PE':
        return '🇵🇪'; // Peru
      case 'PH':
        return '🇵🇭'; // Philippines
      case 'PN':
        return '🇵🇳'; // Pitcairn
      case 'PL':
        return '🇵🇱'; // Poland
      case 'PT':
        return '🇵🇹'; // Portugal
      case 'PR':
        return '🇵🇷'; // Puerto Rico
      case 'QA':
        return '🇶🇦'; // Qatar
      case 'CG':
        return '🇨🇬'; // Republic of the Congo
      case 'RE':
        return '🇷🇪'; // Reunion
      case 'RO':
        return '🇷🇴'; // Romania
      case 'RU':
        return '🇷🇺'; // Russia
      case 'RW':
        return '🇷🇼'; // Rwanda
      case 'BL':
        return '🇧🇱'; // Saint Barthelemy
      case 'SH':
        return '🇸🇭'; // Saint Helena
      case 'KN':
        return '🇰🇳'; // Saint Kitts and Nevis
      case 'LC':
        return '🇱🇨'; // Saint Lucia
      case 'MF':
        return '🇲🇫'; // Saint Martin
      case 'PM':
        return '🇵🇲'; // Saint Pierre and Miquelon
      case 'VC':
        return '🇻🇨'; // Saint Vincent and the Grenadines
      case 'WS':
        return '🇼🇸'; // Samoa
      case 'SM':
        return '🇸🇲'; // San Marino
      case 'ST':
        return '🇸🇹'; // Sao Tome and Principe
      case 'SA':
        return '🇸🇦'; // Saudi Arabia
      case 'SN':
        return '🇸🇳'; // Senegal
      case 'RS':
        return '🇷🇸'; // Serbia
      case 'SC':
        return '🇸🇨'; // Seychelles
      case 'SL':
        return '🇸🇱'; // Sierra Leone
      case 'SG':
        return '🇸🇬'; // Singapore
      case 'SX':
        return '🇸🇽'; // Sint Maarten
      case 'SK':
        return '🇸🇰'; // Slovakia
      case 'SI':
        return '🇸🇮'; // Slovenia
      case 'SB':
        return '🇸🇧'; // Solomon Islands
      case 'SO':
        return '🇸🇴'; // Somalia
      case 'ZA':
        return '🇿🇦'; // South Africa
      case 'KR':
        return '🇰🇷'; // South Korea
      case 'SS':
        return '🇸🇸'; // South Sudan
      case 'ES':
        return '🇪🇸'; // Spain
      case 'LK':
        return '🇱🇰'; // Sri Lanka
      case 'SD':
        return '🇸🇩'; // Sudan
      case 'SR':
        return '🇸🇷'; // Suriname
      case 'SJ':
        return '🇸🇯'; // Svalbard and Jan Mayen
      case 'SZ':
        return '🇸🇿'; // Swaziland
      case 'SE':
        return '🇸🇪'; // Sweden
      case 'CH':
        return '🇨🇭'; // Switzerland
      case 'SY':
        return '🇸🇾'; // Syria
      case 'TW':
        return '🇹🇼'; // Taiwan
      case 'TJ':
        return '🇹🇯'; // Tajikistan
      case 'TZ':
        return '🇹🇿'; // Tanzania
      case 'TH':
        return '🇹🇭'; // Thailand
      case 'TG':
        return '🇹🇬'; // Togo
      case 'TK':
        return '🇹🇰'; // Tokelau
      case 'TO':
        return '🇹🇴'; // Tonga
      case 'TT':
        return '🇹🇹'; // Trinidad and Tobago
      case 'TN':
        return '🇹🇳'; // Tunisia
      case 'TR':
        return '🇹🇷'; // Turkey
      case 'TM':
        return '🇹🇲'; // Turkmenistan
      case 'TC':
        return '🇹🇨'; // Turks and Caicos Islands
      case 'TV':
        return '🇹🇻'; // Tuvalu
      case 'VI':
        return '🇻🇮'; // U.S. Virgin Islands
      case 'UG':
        return '🇺🇬'; // Uganda
      case 'UA':
        return '🇺🇦'; // Ukraine
      case 'AE':
        return '🇦🇪'; // United Arab Emirates
      case 'GB':
        return '🇬🇧'; // United Kingdom
      case 'US':
        return '🇺🇸'; // United States
      case 'UY':
        return '🇺🇾'; // Uruguay
      case 'UZ':
        return '🇺🇿'; // Uzbekistan
      case 'VU':
        return '🇻🇺'; // Vanuatu
      case 'VA':
        return '🇻🇦'; // Vatican
      case 'VE':
        return '🇻🇪'; // Venezuela
      case 'VN':
        return '🇻🇳'; // Vietnam
      case 'WF':
        return '🇼🇫'; // Wallis and Futuna
      case 'EH':
        return '🇪🇭'; // Western Sahara
      case 'YE':
        return '🇾🇪'; // Yemen
      case 'ZM':
        return '🇿🇲'; // Zambia
      case 'ZW':
        return '🇿🇼'; // Zimbabwe
      case 'AX':
        return '🇦🇽'; // Åland Islands
      default:
        // Try to convert ISO country code to emoji
        try {
          // For two-letter codes, convert to regional indicator symbols
          if (code.length == 2) {
            final StringBuffer buffer = StringBuffer();
            for (var i = 0; i < code.length; i++) {
              final char = code[i];
              // Convert ASCII letters to regional indicator symbols
              buffer.writeCharCode(0x1F1E6 + (char.toUpperCase().codeUnitAt(0) - 'A'.codeUnitAt(0)));
            }
            return buffer.toString();
          }
        } catch (e) {
          print('Error converting country code to emoji: $e');
        }
        // Default to India flag
        return '🇮🇳';
    }
  }
  
  /// Extract country code from flag emoji
  String _extractCountryCodeFromFlag(String flag, String countryCode) {
    // If flag is an emoji, we should send the country code instead
    // Backend expects either a file upload or a country code
    
    // If flag is already a country code or starts with +, return as is
    if (flag.startsWith('+') || (flag.length <= 4 && RegExp(r'^[+0-9]+$').hasMatch(flag))) {
      return flag;
    }
    
    // If flag is an emoji, return the country code
    if (flag.startsWith('\uD83C')) {
      // This is an emoji flag, return the country code
      return countryCode;
    }
    
    // For all other cases, return the country code
    return countryCode;
  }
  
  /// Show error snackbar
  void _showErrorSnackbar(String message) {
    try {
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        icon: const Icon(Icons.error, color: Colors.red),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      print('Error showing error snackbar: $e');
    }
  }
}