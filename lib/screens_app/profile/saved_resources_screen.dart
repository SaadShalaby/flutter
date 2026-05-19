import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ehnama3ak/core/localization/app_localizations.dart';
import 'package:ehnama3ak/screens_app/profile/presentation/cubit/profile_cubit.dart';
import 'package:ehnama3ak/screens_app/profile/presentation/cubit/profile_state.dart';
import 'package:ehnama3ak/models/post_model.dart';
import 'package:ehnama3ak/models/saved_item_model.dart';
import 'package:ehnama3ak/core/widgets/modern/modern_card.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SavedResourcesScreen extends StatefulWidget {
  const SavedResourcesScreen({super.key});
  @override
  State<SavedResourcesScreen> createState() => _SavedResourcesScreenState();
}

class _SavedResourcesScreenState extends State<SavedResourcesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().loadSavedResources();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savedResourcesTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            context.read<ProfileCubit>().resetToProfile();
            Navigator.pop(context);
          },
        ),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state is SavedResourcesLoading) return const Center(child: CircularProgressIndicator());
          if (state is ProfileError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(state.message, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.read<ProfileCubit>().loadSavedResources(),
                child: Text(l10n.retry),
              ),
            ]));
          }
          if (state is SavedResourcesSuccess) {
            if (state.resources.isEmpty) {
              return Center(child: Text(l10n.noSavedResources, style: const TextStyle(color: Colors.grey)));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.resources.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = state.resources[index];
                String imageUrl = '';
                String title = '';
                String subtitle = '';

                if (item.contentType == 'post' && item.data is PostModel) {
                  final post = item.data as PostModel;
                  imageUrl = post.postImage ?? '';
                  title = post.userName;
                  subtitle = post.postText.length > 30 ? '${post.postText.substring(0, 30)}...' : post.postText;
                } else if (item.data is ResourceModel) {
                  final resource = item.data as ResourceModel;
                  imageUrl = resource.coverImageUrl ?? '';
                  title = resource.title;
                  subtitle = resource.type;
                }

                return ModernCard(
                  padding: EdgeInsets.zero,
                  borderRadius: 12,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(width: 60, height: 60, color: Colors.grey[200]),
                              errorWidget: (_, __, ___) => Container(width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.bookmark)),
                            )
                          : Container(width: 60, height: 60, color: Colors.grey[300], child: const Icon(Icons.bookmark)),
                    ),
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFF0DA5FE))),
                    trailing: const Icon(Icons.open_in_new, color: Colors.grey),
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
