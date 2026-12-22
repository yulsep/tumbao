import { getLocales } from 'expo-localization';
import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';

import en from './locales/en.json';
import es from './locales/es.json';

const DEFAULT_LANGUAGE = 'es';

// Use the phone language; anything other than English or Spanish falls back to Spanish.
const deviceLanguage = getLocales()[0]?.languageCode ?? DEFAULT_LANGUAGE;

// i18next's documented setup; the named `use` export would read like a React hook.
// eslint-disable-next-line import/no-named-as-default-member
i18n.use(initReactI18next).init({
  resources: {
    es: { translation: es },
    en: { translation: en },
  },
  lng: deviceLanguage,
  fallbackLng: DEFAULT_LANGUAGE,
  interpolation: { escapeValue: false },
});

export default i18n;
