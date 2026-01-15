<template>
  <div class="admin-container">
    <div class="search-wrapper">
      <div class="search-and-buttons-container">
        <div class="search-area">
          <el-text class="mx-1">用户名</el-text>
          <el-input v-model="search_username" 
            placeholder="请输入用户名" 
            style="width: 160px; margin: 0 8px;"
            clearable
          />
          <el-text class="mx-1">姓名</el-text>
          <el-input 
            v-model="search_realname" 
            placeholder="请输入姓名" 
            style="width: 160px; margin: 0 8px;"
            clearable
          />
          <el-text class="mx-1">状态</el-text>
          <el-select
            v-model="search_status"
            placeholder="请选择状态"
            style="width: 140px; margin: 0 8px;"
            clearable
          >
            <el-option
              v-for="status in statusOptions"
              :key="status.value"
              :label="status.label"
              :value="status.value"
            />
          </el-select>
          <el-button @click="handleReset" style="margin-left: 8px;">
            <el-icon><RefreshLeft /></el-icon>
            重置
          </el-button>
        </div>

        <div class="action-button-group">
          <el-button-group>
            <el-button 
              type="danger" 
              @click="handleBatchDelete" 
              :disabled="multipleSelection.length === 0"
            >
              <el-icon><Delete /></el-icon>
              批量删除
            </el-button>

            <el-button type="primary" @click="handleAdd">
              <el-icon><Plus /></el-icon>
              新增管理员
            </el-button>
          </el-button-group>
        </div>
      </div>
    </div>

    <div class="table-wrapper">
      <el-table 
        :data="currentTableData" 
        style="width: 100%"
        class="custom-table"
        stripe
        @selection-change="handleSelectionChange"
        table-layout="auto"
      >
        <el-table-column type="selection" width="55" fixed="left" :selectable="(row) => row.username !== 'admin'" />
        <el-table-column prop="username" label="用户名" min-width="150" sortable show-overflow-tooltip />
        <el-table-column prop="realname" label="姓名" min-width="150" sortable show-overflow-tooltip />
        <el-table-column label="状态" min-width="120" sortable>
          <template #default="scope">
            <el-tag 
              :type="scope.row.status === 1 ? 'success' : 'danger'" 
              @click="toggleStatus(scope.row)" 
              style="cursor: pointer; max-width: 100%;"
            >
              {{ scope.row.status === 1 ? '启用' : '禁用' }}
              <el-icon style="margin-left: 4px;">
                <Unlock v-if="scope.row.status === 1" />
                <Lock v-else />
              </el-icon>
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" min-width="180" sortable>
          <template #default="scope">
            <span style="font-size: 12px; color: #666;">{{ scope.row.createTime }}</span>
          </template>
        </el-table-column>
        <el-table-column label="最后登录时间" min-width="180" sortable>
          <template #default="scope">
            <span style="font-size: 12px; color: #666;">{{ scope.row.lastLogin }}</span>
          </template>
        </el-table-column>
        <el-table-column fixed="right" label="操作" width="180">
          <template #default="scope">
            <div class="table-operation-btn-group">
              <el-button 
                type="primary" 
                size="small"
                @click="handleEdit(scope.row)"
                :disabled="scope.row.username === 'admin'"
              >
                <el-icon><Edit /></el-icon>
                编辑
              </el-button>
              <el-button 
                type="danger" 
                size="small"
                @click="handleDelete(scope.row)"
                :disabled="scope.row.username === 'admin'"
              >
                <el-icon><Delete /></el-icon>
                删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
      
      <div v-if="currentTableData.length === 0" class="empty-state">
        <el-icon><UserFilled /></el-icon>
        <div class="empty-text">暂无管理员数据，点击"新增管理员"按钮创建</div>
      </div>
    </div>

    <div class="pagination-wrapper" v-if="filteredData.length > 0">
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :page-sizes="[5, 10, 20, 50, 100]"
        :background="background"
        layout="total, sizes, prev, pager, next, jumper"
        :total="filteredData.length"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </div>

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="400px" class="custom-dialog">
      <el-form :model="form" :label-width="formLabelWidth" class="custom-form">
        <el-form-item label="用户名" required v-if="dialogTitle === '新增管理员'">
          <el-input v-model="form.username" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="姓名" required>
          <el-input v-model="form.realname" placeholder="请输入姓名" />
        </el-form-item>
        <el-form-item label="状态" required>
          <el-radio-group v-model="form.status">
            <el-radio :label="1">启用</el-radio>
            <el-radio :label="0">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="密码" :required="dialogTitle === '新增管理员'">
          <el-input v-model="form.password" type="password" placeholder="请输入密码" />
          <template #append>
            <el-tooltip content="留空则不修改密码">
              <el-icon><QuestionFilled /></el-icon>
            </el-tooltip>
          </template>
        </el-form-item>
        <el-form-item label="确认密码" :required="dialogTitle === '新增管理员'">
          <el-input v-model="form.confirmPassword" type="password" placeholder="请再次输入密码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="submitForm">确定</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import {
  RefreshLeft,
  Plus,
  Edit,
  Delete,
  Lock,
  Unlock,
  UserFilled,
  QuestionFilled
} from '@element-plus/icons-vue'
import {
  ref,
  computed,
  onMounted
} from 'vue'
import {
  ElMessage,
  ElMessageBox
} from 'element-plus'
import axios from 'axios'

const tableData = ref([])

const getUserList = async () => {
  try {
    const res = await axios.get('/user/list')
    tableData.value = res.data.data.userlist || []
  } catch (err) {
    ElMessage.error('获取管理员列表失败：' + err.message)
  }
}

onMounted(() => {
  getUserList()
})

const currentPage = ref(1)
const pageSize = ref(10)
const background = ref(true)

const dialogVisible = ref(false)
const dialogTitle = ref('')
const formLabelWidth = '100px'
const form = ref({
  username: '',
  realname: '',
  status: 1,
  password: '',
  confirmPassword: ''
})

const multipleSelection = ref([])

const search_username = ref('')
const search_realname = ref('')
const search_status = ref('')

const statusOptions = [
  { label: '启用', value: 1 },
  { label: '禁用', value: 0 }
]

const filteredData = computed(() => {
  return tableData.value.filter(item =>
    item.username.includes(search_username.value) &&
    item.realname.includes(search_realname.value) &&
    (search_status.value === '' || item.status === parseInt(search_status.value))
  )
})

const currentTableData = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value
  const end = start + pageSize.value
  return filteredData.value.slice(start, end)
})

function handleSizeChange(size) {
  pageSize.value = size
}

function handleCurrentChange(page) {
  currentPage.value = page
}

function handleReset() {
  search_username.value = ''
  search_realname.value = ''
  search_status.value = ''
  currentPage.value = 1
}

function handleDelete(row) {
  if (row.username === 'admin') {
    ElMessage.warning('不能删除超级管理员账户')
    return
  }

  ElMessageBox.confirm('确定删除该管理员吗?', '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      await axios.get('/user/delete', {
        params: { username: row.username }
      })
      ElMessage.success('删除成功')
      await getUserList()
    } catch (err) {
      ElMessage.error('删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

function handleBatchDelete() {
  if (multipleSelection.value.length === 0) {
    ElMessage.warning('请至少选择一条数据')
    return
  }

  const hasAdmin = multipleSelection.value.some(item => item.username === 'admin')
  if (hasAdmin) {
    ElMessage.warning('不能删除超级管理员账户')
    return
  }

  ElMessageBox.confirm(`确定删除选中的${multipleSelection.value.length}条数据吗?`, '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      for (const item of multipleSelection.value) {
        await axios.get('/user/delete', { params: { username: item.username } })
      }
      ElMessage.success('批量删除成功')
      multipleSelection.value = []
      await getUserList()
    } catch (err) {
      ElMessage.error('批量删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

function handleAdd() {
  dialogTitle.value = '新增管理员'
  form.value = {
    username: '',
    realname: '',
    status: 1,
    password: '',
    confirmPassword: ''
  }
  dialogVisible.value = true
}

function handleEdit(row) {
  dialogTitle.value = '编辑管理员'
  form.value = {
    ...row,
    password: '',
    confirmPassword: ''
  }
  dialogVisible.value = true
}

async function submitForm() {
  if (!form.value.username && dialogTitle.value === '新增管理员') {
    ElMessage.error('请输入用户名')
    return
  }
  if (!form.value.realname) {
    ElMessage.error('请输入姓名')
    return
  }

  try {
    if (dialogTitle.value === '新增管理员') {
      if (!form.value.password) {
        ElMessage.error('请输入密码')
        return
      }
      if (form.value.password.length < 6) {
        ElMessage.error('密码长度不能少于6位')
        return
      }
      if (form.value.password !== form.value.confirmPassword) {
        ElMessage.error('两次输入的密码不一致')
        return
      }

      await axios.get('/user/register', {
        params: {
          username: form.value.username,
          password: form.value.password,
          realname: form.value.realname,
          status: form.value.status
        }
      })
      ElMessage.success('新增成功')
    } else {
      await axios.get('/user/update', {
        params: {
          username: form.value.username,
          realname: form.value.realname,
          status: form.value.status,
          password: form.value.password,
          confirmPassword: form.value.confirmPassword
        }
      })
      ElMessage.success('修改成功')
    }

    dialogVisible.value = false
    await getUserList()
  } catch (err) {
    ElMessage.error(`${dialogTitle.value === '新增管理员' ? '新增' : '修改'}失败：` + err.message)
  }
}

async function toggleStatus(row) {
  if (row.username === 'admin') {
    ElMessage.warning('不能禁用超级管理员账户')
    return
  }

  const newStatus = row.status === 1 ? 0 : 1
  const statusText = newStatus === 1 ? '启用' : '禁用'

  try {
    await ElMessageBox.confirm(`确定要${statusText}该管理员账户吗?`, '提示', {
      type: 'warning'
    })

    await axios.get('/user/update', {
      params: {
        username: row.username,
        status: newStatus,
        realname: row.realname,
        password: '',
        confirmPassword: ''
      }
    })
    ElMessage.success(`${statusText}成功`)
    await getUserList()
  } catch (err) {
    ElMessage.info('已取消操作')
  }
}

function handleSelectionChange(val) {
  multipleSelection.value = val
}
</script>

<style scoped>
.admin-container {
  padding: 0;
  margin: 0;
  min-height: calc(100vh - 40px);
  background-color: #f5f7fa;
  width: 100%;
}

.search-wrapper {
  background: #ffffff;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
  padding: 12px 16px;
  margin-bottom: 8px;
  border: 1px solid #e5e7eb;
  border-radius: 6px;
}

.search-and-buttons-container {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
  flex-wrap: wrap;
  gap: 8px;
}

.search-area {
  margin: 0;
  padding: 4px 0;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 4px;
  background-color: transparent;
}

.action-button-group {
  display: flex;
  align-items: center;
  margin: 0;
  padding: 0;
}

.action-button-group .el-button-group {
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
  overflow: hidden;
  border-radius: 6px;
}

.action-button-group .el-button {
  border-radius: 0;
  font-weight: 500;
  letter-spacing: 0.3px;
  padding: 8px 12px;
}

.table-wrapper {
  overflow: hidden;
  background-color: #fff;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
  border: 1px solid #e5e7eb;
  margin-bottom: 8px;
  padding: 0;
  overflow-x: auto;
  border-radius: 6px;
}

.custom-table {
  width: 100%;
  min-width: 1000px;
  background-color: #fff;
  margin: 0;
}

:deep(.el-table__header-wrapper) {
  background: #1890ff !important;
  border-top-left-radius: 6px;
  border-top-right-radius: 6px;
}

:deep(.el-table__header-cell) {
  background: transparent !important;
  color: white !important;
  font-weight: 500;
  letter-spacing: 0.3px;
  padding: 8px 10px !important;
  border: none !important;
  white-space: nowrap !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
}

:deep(.el-table__cell) {
  padding: 8px 10px !important;
  border-bottom: 1px solid #f0f2f5 !important;
  text-align: center !important;
  white-space: nowrap !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
}

.table-operation-btn-group {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 4px;
  width: 100%;
  height: 100%;
}

:deep(.el-tag) {
  max-width: 100% !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
  white-space: nowrap !important;
  padding: 4px 8px !important;
  font-weight: 500 !important;
  letter-spacing: 0.3px !important;
  display: inline-flex !important;
  align-items: center !important;
  justify-content: center !important;
  border-radius: 4px;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 200px;
  color: #909399;
  font-size: 14px;
  background: #fafafa;
  margin: 0;
  padding: 0;
}

.pagination-wrapper {
  background: #ffffff;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
  padding: 8px 0;
  display: flex;
  justify-content: center;
  margin: 0;
  border: 1px solid #e5e7eb;
  border-radius: 6px;
}

:deep(.custom-dialog) {
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

:deep(.el-dialog__header) {
  background: #1890ff !important;
  padding: 12px 20px !important;
  border-top-left-radius: 8px;
  border-top-right-radius: 8px;
}

:deep(.el-dialog__body) {
  background: #f8f9fa !important;
  padding: 15px !important;
}

.custom-form {
  background: white;
  padding: 12px;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
  margin: 0;
  border-radius: 6px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin: 0;
  padding: 0;
}

.dialog-footer .el-button {
  font-weight: 500;
  padding: 8px 16px;
  border-radius: 6px;
}

.el-button {
  font-weight: 500;
  letter-spacing: 0.3px;
  padding: 8px 12px;
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.05);
  border-radius: 6px;
}

.el-button--primary {
  background: #1890ff;
  border: none;
}

.el-button--danger {
  background: #ff4d4f;
  border: none;
}

:deep(.el-input__wrapper),
:deep(.el-select__wrapper) {
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03) !important;
  border: 1px solid #dcdfe6;
  height: 32px;
  border-radius: 6px;
}

:deep(.el-radio__inner) {
  width: 14px;
  height: 14px;
  border-radius: 50%;
}
</style>