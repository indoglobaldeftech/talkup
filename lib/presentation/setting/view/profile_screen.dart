import 'package:google_fonts/google_fonts.dart';
import '../../../app_export.dart';
import '../../../widgets/custom_text_form_field.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends GetWidget<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the reactive name value
    controller.name.value = controller.nameController.text;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      resizeToAvoidBottomInset: true, // Handle keyboard properly
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: blueColorDark),
          );
        }
        return _buildBody(context);
      }),
    );
  }  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black87),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'My Profile',
        style: GoogleFonts.poppins(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildBody(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Dismiss keyboard when tapping outside text fields
        controller.dismissKeyboard();
      },
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24, // Keyboard padding
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile header
              _buildProfileHeader(),              
              const SizedBox(height: 32),
              
              // Name field
              _buildNameField(),
              
              const SizedBox(height: 24),
              
              // Country field
              _buildCountryField(context),
              
              const SizedBox(height: 40),
              
              // Update button
              _buildUpdateButton(),
              
              // const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          // const SizedBox(height: 16),
          // Welcome text
          Obx(() {
            // Get display name from controller, fallback to 'Lily' if empty
            String displayName = controller.name.value.isNotEmpty
                ? controller.name.value
                : 'Lily';

            return Text(
              'Welcome, $displayName!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            );
          }),

          const SizedBox(height: 4),
          
          Text(
            'Update your profile information',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Full Name',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 8),

        CustomTextFormField(
          controller: controller.nameController,
          focusNode: controller.nameFocusNode,
          autofocus: false,
          hintText: 'Enter your full name',
          labelText: '',
          fillColor: Colors.white,
          prefix: const Icon(Icons.person_outline, color: blueColorDark),
          validator: controller.validateName,
          textInputAction: TextInputAction.done,
          // onFieldSubmitted: (_) => controller.onFieldSubmitted(),
          hintStyle: GoogleFonts.poppins(
            color: Colors.grey.shade400, // Make sure it's visible
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCountryField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Country',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        
        const SizedBox(height: 8),
        
        GestureDetector(
          onTap: () => controller.showCountryPickerDialog(context),
          child: AbsorbPointer(
            child: CustomTextFormField(
              controller: controller.countryController,
              focusNode: controller.countryFocusNode,
              hintText: 'Select your country',
              labelText: '',
              fillColor: Colors.white,
              prefix: Obx(() => Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  controller.selectedCountryFlag.value,
                  style: const TextStyle(fontSize: 20),
                ),
              )),
              suffix: const Icon(Icons.arrow_drop_down, color: blueColorDark),
              validator: controller.validateCountry,
              readOnly: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => controller.onFieldSubmitted(),
            ),
          ),
        ),
        
        // Country info
        Obx(() => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '${controller.selectedCountryFlag.value} ${controller.selectedCountryName.value}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: Obx(() => ElevatedButton(
        onPressed: controller.isUpdating.value 
          ? null 
          : controller.updateProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: blueColorDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: controller.isUpdating.value
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Updating...',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Text(
              'Update Profile',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
      )),
    );
  }
}