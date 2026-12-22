import { Tabs } from 'expo-router/js-tabs';
import { useTranslation } from 'react-i18next';

import { TabIcon, type TabIconName } from '@/components/ui/tab-icon';
import colors from '@/theme/colors.json';

// The focused tab gets an ivory label and a coral icon.
function renderTabIcon(name: TabIconName) {
  return function TabBarIcon({ focused }: { focused: boolean }) {
    return <TabIcon name={name} color={focused ? colors.coral : colors.smoke} />;
  };
}

export default function TabsLayout() {
  const { t } = useTranslation();

  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.ivory,
        tabBarInactiveTintColor: colors.smoke,
        tabBarStyle: { backgroundColor: colors.night, borderTopColor: colors.curtain },
        tabBarLabelStyle: { fontFamily: 'Outfit_500Medium' },
      }}>
      <Tabs.Screen
        name="index"
        options={{ title: t('tabs.agenda'), tabBarIcon: renderTabIcon('agenda') }}
      />
      <Tabs.Screen
        name="courses"
        options={{ title: t('tabs.courses'), tabBarIcon: renderTabIcon('courses') }}
      />
      <Tabs.Screen
        name="venues"
        options={{ title: t('tabs.venues'), tabBarIcon: renderTabIcon('venues') }}
      />
      <Tabs.Screen
        name="my-plans"
        options={{ title: t('tabs.myPlans'), tabBarIcon: renderTabIcon('my-plans') }}
      />
    </Tabs>
  );
}
