<template>
  <div class="login-container">
    <Transition name="login-card">
      <el-card class="login-card">
        <template #header>
          <div class="card-header">
            <h2>景区管理系统登录</h2>
          </div>
        </template>

        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          label-position="top"
          @submit.prevent="handleSubmit"
        >
          <el-form-item label="用户名" prop="name">
            <el-input
              v-model="form.name"
              placeholder="请输入用户名"
              clearable
              size="large"
            >
              <template #prefix>
                <el-icon><User /></el-icon>
              </template>
            </el-input>
          </el-form-item>

          <el-form-item label="密码" prop="pass">
            <el-input
              v-model="form.pass"
              type="password"
              placeholder="请输入密码"
              show-password
              size="large"
            >
              <template #prefix>
                <el-icon><Lock /></el-icon>
              </template>
            </el-input>
          </el-form-item>

          <div class="form-options">
            <el-checkbox v-model="form.remember">记住我</el-checkbox>
            <el-link type="primary" @click="handleForgot">忘记密码？</el-link>
          </div>

          <el-form-item>
            <el-button
              type="primary"
              native-type="submit"
              :loading="loading"
              size="large"
              style="width: 100%"
            >
              {{ loading ? '登录中...' : '登录' }}
            </el-button>
          </el-form-item>

          <el-form-item>
            <el-button
              type="default"
              @click="handleVisitorLogin"
              size="large"
              style="width: 100%; margin-top: 10px"
            >
              游客登录
            </el-button>
          </el-form-item>
        </el-form>
      </el-card>
    </Transition>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { User, Lock } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import axios from 'axios'
import dayjs from 'dayjs'

const router = useRouter()
const formRef = ref(null)
const loading = ref(false)

const form = reactive({
  name: '',
  pass: '',
  remember: false
})

const rules = reactive({
  name: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '长度在 3 到 20 个字符', trigger: 'blur' }
  ],
  pass: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度不能少于6位', trigger: 'blur' }
  ]
})

const getRememberedUser = () => {
  try {
    const remembered = localStorage.getItem('rememberedUser')
    if (remembered) {
      const { name, pass } = JSON.parse(remembered)
      form.name = name
      form.pass = pass
      form.remember = true
    }
  } catch (error) {
    console.error('读取记住的账号密码失败：', error)
  }
}

onMounted(() => {
  getRememberedUser()
})

const updateLastLoginTime = async (username) => {
  try {
    const lastLogin = dayjs().format('YYYY-MM-DD HH:mm:ss')
    await axios.get('/user/update', {
      params: {
        username: username,
        lastLogin: lastLogin
      }
    })
  } catch (error) {
    ElMessage.warning('登录成功，但更新最后登录时间失败：' + error.message)
  }
}

const handleSubmit = async () => {
  if (!formRef.value) return

  const valid = await formRef.value.validate()
  if (valid) {
    try {
      loading.value = true
      const res = await axios.get('/user/login', {
        params: {
          name: form.name,
          pass: form.pass
        }
      })

      const data = res.data
      if (data.code === 200) {
        const userStatus = data.data.loginUser?.status
        if (userStatus === 0) {
          ElMessage.error('该账号已被禁用，无法登录！')
          return
        }

        if (form.remember) {
          localStorage.setItem('rememberedUser', JSON.stringify({
            name: form.name,
            pass: form.pass
          }))
        } else {
          localStorage.removeItem('rememberedUser')
        }

        const username = data.data.loginUser.username
        const userInfo = {
          username: username,
          realname: data.data.loginUser.realname,
          status: data.data.loginUser.status,
          token: `token_${Date.now()}`,
          role: 'user'
        }
        localStorage.setItem('userInfo', JSON.stringify(userInfo))
        localStorage.setItem('token', userInfo.token)
        
        await updateLastLoginTime(username)
        
        ElMessage.success('登录成功！')
        await router.push('/App/renliufenxi')
      } else {
        ElMessage.error(data.message || '登录失败：账号或密码错误')
      }
    } catch (error) {
      console.error('❌ 登录请求异常：', error)
      ElMessage.error('登录失败，请检查服务是否启动或网络连接：' + error.message)
    } finally {
      loading.value = false
    }
  }
}

const handleVisitorLogin = () => {
  const visitorInfo = {
    username: 'visitor_' + Date.now(),
    realname: '游客',
    status: 1,
    token: `visitor_token_${Date.now()}`,
    role: 'visitor'
  }
  localStorage.setItem('userInfo', JSON.stringify(visitorInfo))
  localStorage.setItem('token', visitorInfo.token)
  
  ElMessage.info('已进入游客模式，仅可查看人流分析和天气预报，无增删改查权限！')
  router.push('/App/renliufenxi')
}

const handleForgot = () => {
  ElMessage.info('重置密码功能开发中')
}
</script>

<style scoped>
.login-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  background-image: url('./assets/img/fluent_web_light_2_145a07dcb971527a82b8.svg');
  background-size: cover;
  background-repeat: no-repeat;
  background-position: center center;
  background-attachment: fixed;
}

.login-card {
  width: 100%;
  max-width: 400px;
  border-radius: 12px;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border: none;
}

.login-card-enter-from {
  opacity: 0;
  transform: translateY(30px);
}
.login-card-enter-active {
  transition: all 0.5s ease;
}
.login-card-enter-to {
  opacity: 1;
  transform: translateY(0);
}

.card-header {
  text-align: center;
  color: #333;
}

.form-options {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

:deep(.el-input__wrapper) {
  border-radius: 8px;
}

:deep(.el-button--primary) {
  border-radius: 8px;
  font-weight: 600;
  background: #0055ff;
  border: none;
}

:deep(.el-card__header) {
  padding: 18px 20px;
}

:deep(.el-button--default) {
  border-radius: 8px;
  font-weight: 500;
}
</style>