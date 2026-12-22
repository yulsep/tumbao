import { useTranslation } from 'react-i18next';

import { ScreenPlaceholder } from '@/components/ui/screen-placeholder';

export default function MyPlansScreen() {
  const { t } = useTranslation();

  return <ScreenPlaceholder title={t('tabs.myPlans')} />;
}
