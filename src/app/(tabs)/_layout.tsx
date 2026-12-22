import { Tabs } from 'expo-router/js-tabs';
import { useTranslation } from 'react-i18next';

import colors from '@/theme/colors.json';

export default function TabsLayout() {
  const { t } = useTranslation();

  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.coral,
        tabBarInactiveTintColor: colors.smoke,
        tabBarStyle: { backgroundColor: colors.night, borderTopColor: colors.curtain },
        tabBarLabelStyle: { fontFamily: 'Outfit_500Medium' },
      }}>
      <Tabs.Screen name="index" options={{ title: t('tabs.agenda') }} />
      <Tabs.Screen name="courses" options={{ title: t('tabs.courses') }} />
      <Tabs.Screen name="venues" options={{ title: t('tabs.venues') }} />
      <Tabs.Screen name="my-plans" options={{ title: t('tabs.myPlans') }} />
    </Tabs>
  );
}
