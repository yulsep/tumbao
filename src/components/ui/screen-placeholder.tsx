import { useTranslation } from 'react-i18next';
import { Text, View } from 'react-native';

type ScreenPlaceholderProps = {
  title: string;
};

// Temporary screen body used until each screen is built.
export function ScreenPlaceholder({ title }: ScreenPlaceholderProps) {
  const { t } = useTranslation();

  return (
    <View className="flex-1 items-center justify-center bg-night">
      <Text className="font-outfit-bold text-2xl text-ivory">{title}</Text>
      <Text className="mt-2 font-outfit text-smoke">{t('brand.tagline')}</Text>
    </View>
  );
}
