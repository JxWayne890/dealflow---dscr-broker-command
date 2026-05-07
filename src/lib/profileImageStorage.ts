import { supabase } from './supabase';

const PROFILE_IMAGE_BUCKET = 'broker-assets';
const MAX_IMAGE_BYTES = 3 * 1024 * 1024;

const getExtension = (file: File): string => {
    const typeExtension = file.type.split('/')[1]?.toLowerCase();
    if (typeExtension === 'jpeg') return 'jpg';
    if (typeExtension) return typeExtension;
    return file.name.split('.').pop()?.toLowerCase() || 'png';
};

export const uploadProfileImage = async (file: File, slot: 'logo' | 'headshot'): Promise<string> => {
    if (!file.type.startsWith('image/')) {
        throw new Error('Please upload an image file.');
    }

    if (file.size > MAX_IMAGE_BYTES) {
        throw new Error('Image must be 3MB or smaller.');
    }

    const { data: { user }, error: userError } = await supabase.auth.getUser();
    if (userError || !user) {
        throw new Error('You must be signed in to upload images.');
    }

    const extension = getExtension(file);
    const path = `${user.id}/${slot}-${Date.now()}.${extension}`;

    const { error: uploadError } = await supabase.storage
        .from(PROFILE_IMAGE_BUCKET)
        .upload(path, file, {
            cacheControl: '31536000',
            contentType: file.type,
            upsert: false,
        });

    if (uploadError) {
        throw uploadError;
    }

    const { data } = supabase.storage
        .from(PROFILE_IMAGE_BUCKET)
        .getPublicUrl(path);

    return data.publicUrl;
};
