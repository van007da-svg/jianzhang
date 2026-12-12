import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.jianzhang.family',
  appName: '简账家庭版',
  webDir: 'www',
  bundledWebRuntime: false,
  ios: { contentInset: 'automatic' },
};

export default config;
