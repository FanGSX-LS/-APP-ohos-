<template>
  <div class="comment-container">
    <!-- 搜索区域 -->
    <div class="search-wrapper">
      <div class="search-and-buttons-container">
        <div class="search-area">
          <span class="mx-1">评论用户</span>
          <el-input v-model="searchUsername" placeholder="请输入评论用户" style="width: 160px; margin: 0 8px;" clearable></el-input>
          <span class="mx-1">新闻ID</span>
          <el-input v-model="searchNewsId" placeholder="请输入新闻ID" style="width: 120px; margin: 0 8px;" clearable type="number"></el-input>
          <span class="mx-1">评论内容</span>
          <el-input v-model="searchContent" placeholder="请输入评论内容" style="width: 200px; margin: 0 8px;" clearable></el-input>
          <el-button @click="handleReset" style="margin-left: 8px;">
            <el-icon><RefreshLeft></RefreshLeft></el-icon>
            重置
          </el-button>
        </div>
        <div class="action-button-group">
          <el-button-group>
            <el-button type="danger" @click="handleBatchDelete" :disabled="multipleSelection.length === 0">
              <el-icon><Delete></Delete></el-icon>
              批量删除
            </el-button>
            <el-button type="primary" @click="handleAdd">
              <el-icon><Plus></Plus></el-icon>
              新增评论
            </el-button>
          </el-button-group>
        </div>
      </div>
    </div>

    <!-- 表格区域 -->
    <div class="table-wrapper">
      <el-table :data="currentTableData" style="width: 100%" class="custom-table" stripe @selection-change="handleSelectionChange" table-layout="auto">
        <el-table-column type="selection" width="55" fixed="left"></el-table-column>
        <el-table-column prop="commentId" label="评论ID" width="80" sortable></el-table-column>
        <el-table-column prop="username" label="评论用户" min-width="120" sortable></el-table-column>
        <el-table-column prop="newsId" label="关联新闻ID" width="100" sortable></el-table-column>
        <el-table-column prop="content" label="评论内容" min-width="250" show-overflow-tooltip></el-table-column>
        <el-table-column prop="createTime" label="评论时间" min-width="180" sortable></el-table-column>
        <el-table-column fixed="right" label="操作" width="120">
          <template #default="scope">
            <div class="table-operation-btn-group">
              <el-button type="primary" size="small" @click="handleEdit(scope.row)">
                <el-icon><Edit></Edit></el-icon>
                编辑
              </el-button>
              <el-button type="danger" size="small" @click="handleDelete(scope.row)">
                <el-icon><Delete></Delete></el-icon>
                删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
      <div v-if="currentTableData.length === 0" class="empty-state">
        <el-icon><ChatDotRound></ChatDotRound></el-icon>
        <div class="empty-text">暂无评论数据，点击"新增评论"按钮创建</div>
      </div>
    </div>

    <!-- 分页区域 -->
    <div class="pagination-wrapper" v-if="filteredData.length > 0">
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :page-sizes="[5, 10, 20, 50]"
        :background="background"
        layout="total, sizes, prev, pager, next, jumper"
        :total="filteredData.length"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      ></el-pagination>
    </div>

    <!-- 新增/编辑弹窗 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="500px" class="custom-dialog">
      <el-form :model="form" :label-width="formLabelWidth" class="custom-form">
        <el-form-item label="评论ID" v-if="dialogTitle === '编辑评论'">
          <el-input v-model="form.commentId" disabled placeholder="评论ID" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="评论用户" required>
          <el-input v-model="form.username" placeholder="请输入评论用户（需为系统管理员）" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="新闻ID" required>
          <el-input v-model="form.newsId" type="number" placeholder="请输入关联新闻ID（需存在）" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="评论内容" required>
          <el-input v-model="form.content" type="textarea" :rows="4" placeholder="请输入评论内容" style="width: 100%;"></el-input>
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
  ChatDotRound
} from '@element-plus/icons-vue'
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import axios from 'axios'

// 核心数据定义（确保无语法错误）
const tableData = ref([])
const currentPage = ref(1)
const pageSize = ref(10)
const background = ref(true)
const searchUsername = ref('')
const searchNewsId = ref('')
const searchContent = ref('')
const dialogVisible = ref(false)
const dialogTitle = ref('')
const formLabelWidth = '100px'
const form = ref({
  commentId: '',
  username: '',
  newsId: '',
  content: ''
})
const multipleSelection = ref([])

// 获取评论列表
const getCommentList = async () => {
  try {
    const res = await axios.get('/comment/list')
    tableData.value = res.data.data.commentList || []
  } catch (err) {
    ElMessage.error('获取评论列表失败：' + err.message)
  }
}

onMounted(() => {
  getCommentList()
})

// 过滤数据
const filteredData = computed(() => {
  return tableData.value.filter(item => {
    const matchUsername = item.username.includes(searchUsername.value)
    const matchNewsId = searchNewsId.value === '' || item.newsId === parseInt(searchNewsId.value)
    const matchContent = item.content.includes(searchContent.value)
    return matchUsername && matchNewsId && matchContent
  })
})

// 当前页数据
const currentTableData = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value
  const end = start + pageSize.value
  return filteredData.value.slice(start, end)
})

// 分页方法
const handleSizeChange = (size) => {
  pageSize.value = size
}

const handleCurrentChange = (page) => {
  currentPage.value = page
}

// 重置搜索
const handleReset = () => {
  searchUsername.value = ''
  searchNewsId.value = ''
  searchContent.value = ''
  currentPage.value = 1
}

// 新增评论
const handleAdd = () => {
  dialogTitle.value = '新增评论'
  form.value = {
    username: '',
    newsId: '',
    content: ''
  }
  dialogVisible.value = true
}

// 编辑评论
const handleEdit = (row) => {
  dialogTitle.value = '编辑评论'
  form.value = { ...row }
  dialogVisible.value = true
}

// 提交表单
const submitForm = async () => {
  if (!form.value.username || !form.value.newsId || !form.value.content) {
    ElMessage.error('评论用户、新闻ID、评论内容不能为空')
    return
  }

  try {
    let res
    if (dialogTitle.value === '新增评论') {
      res = await axios.get('/comment/add', {
        params: {
          username: form.value.username,
          newsId: form.value.newsId,
          content: form.value.content
        }
      })
    } else {
      res = await axios.get('/comment/update', {
        params: {
          commentId: form.value.commentId,
          content: form.value.content
        }
      })
    }

    if (res.data.code === 200) {
      ElMessage.success(res.data.message)
      dialogVisible.value = false
      await getCommentList()
    } else {
      ElMessage.error(res.data.message)
    }
  } catch (err) {
    ElMessage.error(`${dialogTitle.value === '新增评论' ? '新增' : '编辑'}失败：` + err.message)
  }
}

// 删除单条评论
const handleDelete = (row) => {
  ElMessageBox.confirm('确定删除该评论吗?', '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      const res = await axios.get('/comment/delete', { params: { commentId: row.commentId } })
      if (res.data.code === 200) {
        ElMessage.success('删除成功')
        await getCommentList()
      } else {
        ElMessage.error('删除失败：' + res.data.message)
      }
    } catch (err) {
      ElMessage.error('删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

// 批量删除评论
const handleBatchDelete = () => {
  if (multipleSelection.value.length === 0) {
    ElMessage.warning('请至少选择一条数据')
    return
  }

  const commentIds = multipleSelection.value.map(item => item.commentId)
  ElMessageBox.confirm(`确定删除选中的${multipleSelection.value.length}条评论吗?`, '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      for (const id of commentIds) {
        await axios.get('/comment/delete', { params: { commentId: id } })
      }
      ElMessage.success('批量删除成功')
      multipleSelection.value = []
      await getCommentList()
    } catch (err) {
      ElMessage.error('批量删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

// 选择事件
const handleSelectionChange = (val) => {
  multipleSelection.value = val
}
</script>

<style scoped>
.comment-container {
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
  min-width: 1200px;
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
</style>
