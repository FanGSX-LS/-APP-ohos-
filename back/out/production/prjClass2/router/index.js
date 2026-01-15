import { createRouter, createWebHistory } from 'vue-router'
import { ElMessage } from 'element-plus'

import Layout from '../views/App.vue'
import login from '../login.vue'
import adminuser from '../views/adminuser.vue'
import gonggao from '../views/gonggao.vue'
import xinwen from '../views/xinwen.vue'
import pinglun from '../views/pinglun.vue'

const routes = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'login',
    component: login,
    meta: {
      title: '登录',
      requiresAuth: false
    }
  },
  {
    path: '/App',
    name: 'App',
    component: Layout,
    meta: {
      title: '系统首页',
      requiresAuth: true
    },
    children: [
      {
        path: '',
        redirect: 'adminuser'
      },
      {
        path: 'adminuser',
        name: 'adminuser',
        component: adminuser,
        meta: {
          title: '管理员管理',
          requiresAuth: true,
          roles: ['user']
        }
      },
      {
        path: 'gonggao',
        name: 'gonggao',
        component: gonggao,
        meta: {
          title: '公告管理',
          requiresAuth: true,
          roles: ['user']
        }
      },
      {
        path: 'xinwen',
        name: 'xinwen',
        component: xinwen,
        meta: {
          title: '新闻管理',
          requiresAuth: true,
          roles: ['user']
        }
      },
      {
        path: 'pinglun',
        name: 'pinglun',
        component: pinglun,
        meta: {
          title: '评论管理',
          requiresAuth: true,
          roles: ['user']
        }
      }
    ]
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/App/adminuser'
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 }
  }
})

router.beforeEach((to, from, next) => {
  document.title = to.meta.title ? `${to.meta.title} - 景区管理系统` : '景区管理系统'

  const token = localStorage.getItem('token')
  const userInfoStr = localStorage.getItem('userInfo')
  let userRole = null
  if (userInfoStr) {
    try {
      const userInfo = JSON.parse(userInfoStr)
      userRole = userInfo.role || null
    } catch (e) {
      localStorage.removeItem('userInfo')
      localStorage.removeItem('token')
      ElMessage.error('用户信息解析失败，请重新登录')
    }
  }

  if (to.meta.requiresAuth && !token) {
    ElMessage.warning('请先登录系统')
    next('/login')
    return
  }

  if (to.path === '/login' && token) {
    next('/App/adminuser')
    return
  }

  if (userRole === 'visitor' && to.meta.roles) {
    if (!to.meta.roles.includes('visitor')) {
      ElMessage.warning('游客无权限访问此页面！')
      next('/login')
      return
    }
  }

  next()
})

router.onError((error) => {
  console.error('路由加载错误：', error)
  ElMessage.error('页面加载失败，请刷新重试')
})

export default router
