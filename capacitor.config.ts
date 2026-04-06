import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.smartcallmaster.app',
  appName: 'Smart Call Master',
  webDir: 'dist',
  server: {
    androidScheme: 'https'
  }
};

export default config;
