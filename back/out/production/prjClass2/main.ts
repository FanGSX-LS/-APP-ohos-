import { createApp } from 'vue'
import App from './AppRoot.vue' 
import axiosHelper from './axios/axiosHelper'
import router from './router' // 引入路由配置
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import * as ElementPlusIconsVue from '@element-plus/icons-vue'
import '@/assets/gc.css'
import 'leaflet/dist/leaflet.css' 
import { zhCn } from 'element-plus/es/locales.mjs'
import 'font-awesome/css/font-awesome.min.css';
import dayjs from 'dayjs'
import * as Icons from '@ant-design/icons-vue'

const app = createApp(App)

for (const [key, component] of Object.entries(ElementPlusIconsVue)) {
  app.component(key, component)
}
for (const [key, component] of Object.entries(Icons)) {
  app.component(key, component)
}

app.use(router)
app.use(ElementPlus, { locale: zhCn });
app.use(axiosHelper)

app.config.globalProperties.$dayjs = dayjs
app.config.globalProperties.$axios = axiosHelper;

app.mount('#app')