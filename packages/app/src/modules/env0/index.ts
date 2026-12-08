import { convertLegacyPlugin } from '@backstage/core-compat-api';
import {
  convertLegacyEntityCardExtension,
  convertLegacyEntityContentExtension,
} from '@backstage/plugin-catalog-react/alpha';
import {
  env0Plugin,
  Env0TabComponent,
  Env0EnvironmentDetailsCard,
  isEnv0Available,
} from '@env0/backstage-plugin-env0';

// The env0 plugin targets the legacy frontend system (EntityPage.tsx); this app
// uses the new one, so the tab and card are adapted here.
export const env0FrontendPlugin = convertLegacyPlugin(env0Plugin, {
  extensions: [
    convertLegacyEntityContentExtension(Env0TabComponent, {
      name: 'env0',
      path: '/env0',
      title: 'env zero',
      filter: isEnv0Available,
    }),
    convertLegacyEntityCardExtension(Env0EnvironmentDetailsCard, {
      name: 'env0',
      filter: isEnv0Available,
    }),
  ],
});
