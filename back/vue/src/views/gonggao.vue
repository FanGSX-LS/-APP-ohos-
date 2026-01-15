<template>
  <div class="admin-container">
    <div class="search-wrapper">
      <div class="search-and-buttons-container">
        <div class="search-area">
          <el-text class="mx-1">标题</el-text>
          <el-input v-model="search_title"
                    placeholder="请输入公告标题"
                    style="width: 200px; margin: 0 8px;"
                    clearable
          />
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
              新增公告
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
        <el-table-column type="selection" width="55" fixed="left" />
        <el-table-column prop="id" label="ID" width="80" sortable show-overflow-tooltip />
        <el-table-column prop="title" label="公告标题" min-width="200" sortable show-overflow-tooltip />
        <el-table-column prop="content" label="公告内容" min-width="300" show-overflow-tooltip />
        <el-table-column prop="datetime" label="发布时间" min-width="180" sortable>
          <template #default="scope">
            <span style="font-size: 12px; color: #666;">{{ scope.row.datetime }}</span>
          </template>
        </el-table-column>
        <el-table-column fixed="right" label="操作" width="180">
          <template #default="scope">
            <div class="table-operation-btn-group">
              <el-button
                type="primary"
                size="small"
                @click="handleEdit(scope.row)"
              >
                <el-icon><Edit /></el-icon>
                编辑
              </el-button>
              <el-button
                type="danger"
                size="small"
                @click="handleDelete(scope.row)"
              >
                <el-icon><Delete /></el-icon>
                删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <div v-if="currentTableData.length === 0" class="empty-state">
        <el-icon><Message /></el-icon>
        <div class="empty-text">暂无公告数据，点击"新增公告"按钮创建</div>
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

    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="600px" class="custom-dialog">
      <el-form :model="form" :label-width="formLabelWidth" class="custom-form">
        <el-form-item label="公告标题" required>
          <el-input v-model="form.title" placeholder="请输入公告标题" />
        </el-form-item>
        <el-form-item label="公告内容" required>
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="6"
            placeholder="请输入公告内容"
          />
        </el-form-item>
        <el-form-item label="发布时间" required v-if="dialogTitle === '编辑公告'">
          <el-date-picker
            v-model="form.datetime"
            type="datetime"
            placeholder="选择发布时间"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss"
            style="width: 100%;"
          />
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
  Message, // 替换原来的UserFilled图标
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

// 公告列表数据
const tableData = ref([])

// 获取公告列表
const getNoticeList = async () => {
  try {
    const res = await axios.get('/gonggao/list')
    tableData.value = res.data.data.gonggaoList || []
  } catch (err) {
    ElMessage.error('获取公告列表失败：' + err.message)
  }
}

onMounted(() => {
  getNoticeList()
})

// 分页相关
const currentPage = ref(1)
const pageSize = ref(10)
const background = ref(true)

// 弹窗相关
const dialogVisible = ref(false)
const dialogTitle = ref('')
const formLabelWidth = '100px'
const form = ref({
  id: '',
  title: '',
  content: '',
  datetime: ''
})

// 批量选择
const multipleSelection = ref([])

// 搜索条件
const search_title = ref('')

// 过滤数据
const filteredData = computed(() => {
  return tableData.value.filter(item =>
    item.title.includes(search_title.value)
  )
})

// 当前页数据
const currentTableData = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value
  const end = start + pageSize.value
  return filteredData.value.slice(start, end)
})

// 分页大小改变
function handleSizeChange(size) {
  pageSize.value = size
}

// 当前页改变
function handleCurrentChange(page) {
  currentPage.value = page
}

// 重置搜索
function handleReset() {
  search_title.value = ''
  currentPage.value = 1
}

// 删除单条公告
function handleDelete(row) {
  ElMessageBox.confirm('确定删除该公告吗?', '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      await axios.get('/gonggao/delete', {
        params: { id: row.id }
      })
      ElMessage.success('删除成功')
      await getNoticeList()
    } catch (err) {
      ElMessage.error('删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

// 批量删除公告
function handleBatchDelete() {
  if (multipleSelection.value.length === 0) {
    ElMessage.warning('请至少选择一条数据')
    return
  }

  ElMessageBox.confirm(`确定删除选中的${multipleSelection.value.length}条公告吗?`, '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      // 批量删除，可根据后端实际情况调整（建议后端提供批量删除接口）
      for (const item of multipleSelection.value) {
        await axios.get('/gonggao/delete', { params: { id: item.id } })
      }
      ElMessage.success('批量删除成功')
      multipleSelection.value = []
      await getNoticeList()
    } catch (err) {
      ElMessage.error('批量删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

// 新增公告
function handleAdd() {
  dialogTitle.value = '新增公告'
  form.value = {
    id: '',
    title: '',
    content: '',
    datetime: ''
  }
  dialogVisible.value = true
}

// 编辑公告
function handleEdit(row) {
  dialogTitle.value = '编辑公告'
  form.value = {
    ...row
  }
  dialogVisible.value = true
}

// 提交表单（新增/编辑）
async function submitForm() {
  // 表单验证
  if (!form.value.title) {
    ElMessage.error('请输入公告标题')
    return
  }
  if (!form.value.content) {
    ElMessage.error('请输入公告内容')
    return
  }

  try {
    if (dialogTitle.value === '新增公告') {
      // 新增公告
      await axios.get('/gonggao/add', {
        params: {
          title: form.value.title,
          content: form.value.content
        }
      })
      ElMessage.success('新增公告成功')
    } else {
      // 编辑公告
      if (!form.value.datetime) {
        ElMessage.error('请选择发布时间')
        return
      }
      await axios.get('/gonggao/update', {
        params: {
          id: form.value.id,
          title: form.value.title,
          content: form.value.content,
          datetime: form.value.datetime
        }
      })
      ElMessage.success('修改公告成功')
    }

    dialogVisible.value = false
    await getNoticeList()
  } catch (err) {
    ElMessage.error(`${dialogTitle.value === '新增公告' ? '新增' : '修改'}失败：` + err.message)
  }
}

// 选择事件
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

:deep(.el-dialog__header span) {
  color: white !important;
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

:deep(.el-textarea__wrapper) {
  box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03) !important;
  border: 1px solid #dcdfe6;
  border-radius: 6px;
}

:deep(.el-radio__inner) {
  width: 14px;
  height: 14px;
  border-radius: 50%;
}
</style>
