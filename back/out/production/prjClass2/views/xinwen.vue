<template>
  <div class="news-container">
    <!-- 搜索区域 -->
    <div class="search-wrapper">
      <div class="search-and-buttons-container">
        <div class="search-area">
          <span class="mx-1">发布用户</span>
          <el-input v-model="searchUsername" placeholder="请输入发布用户" style="width: 160px; margin: 0 8px;" clearable></el-input>
          <span class="mx-1">新闻标题</span>
          <el-input v-model="searchTitle" placeholder="请输入新闻标题" style="width: 200px; margin: 0 8px;" clearable></el-input>
          <el-button @click="handleReset" style="margin-left: 8px;">
            <el-icon><RefreshLeft /></el-icon>
            重置
          </el-button>
        </div>
        <div class="action-button-group">
          <el-button-group>
            <el-button type="danger" @click="handleBatchDelete" :disabled="multipleSelection.length === 0">
              <el-icon><Delete /></el-icon>
              批量删除
            </el-button>
            <el-button type="primary" @click="handleAdd">
              <el-icon><Plus /></el-icon>
              新增新闻
            </el-button>
          </el-button-group>
        </div>
      </div>
    </div>

    <!-- 表格区域 -->
    <div class="table-wrapper">
      <el-table :data="currentTableData" style="width: 100%" class="custom-table" stripe @selection-change="handleSelectionChange" table-layout="auto">
        <el-table-column type="selection" width="55" fixed="left"></el-table-column>
        <el-table-column prop="newsId" label="新闻ID" width="80" sortable></el-table-column>
        <el-table-column prop="username" label="发布用户" min-width="120" sortable></el-table-column>
        <el-table-column prop="title" label="新闻标题" min-width="200" show-overflow-tooltip></el-table-column>
        <el-table-column prop="content" label="新闻内容" min-width="250" show-overflow-tooltip></el-table-column>
        <el-table-column label="新闻图片" min-width="100">
          <template #default="scope">
            <el-avatar v-if="scope.row.image" :src="scope.row.image" size="small" @click="handleImagePreview(scope.row.image)" style="cursor: pointer;"></el-avatar>
            <span v-else>无</span>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="发布时间" min-width="180" sortable></el-table-column>
        <el-table-column fixed="right" label="操作" width="120">
          <template #default="scope">
            <div class="table-operation-btn-group">
              <el-button type="primary" size="small" @click="handleEdit(scope.row)">
                <el-icon><Edit /></el-icon>
                编辑
              </el-button>
              <el-button type="danger" size="small" @click="handleDelete(scope.row)">
                <el-icon><Delete /></el-icon>
                删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
      <div v-if="currentTableData.length === 0" class="empty-state">
        <el-icon><Document /></el-icon>
        <div class="empty-text">暂无新闻数据，点击"新增新闻"按钮创建</div>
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
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="600px" class="custom-dialog">
      <el-form :model="form" :label-width="formLabelWidth" class="custom-form">
        <el-form-item label="新闻ID" v-if="dialogTitle === '编辑新闻'">
          <el-input v-model="form.newsId" disabled placeholder="新闻ID" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="发布用户" required>
          <el-input v-model="form.username" placeholder="请输入发布用户" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="新闻标题" required>
          <el-input v-model="form.title" placeholder="请输入新闻标题" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="新闻内容" required>
          <el-input v-model="form.content" type="textarea" :rows="4" placeholder="请输入新闻内容" style="width: 100%;"></el-input>
        </el-form-item>
        <el-form-item label="新闻图片URL">
          <el-input v-model="form.image" placeholder="请输入图片URL（留空则无）" style="width: 100%; margin-bottom: 10px;"></el-input>
          <el-avatar v-if="form.image" :src="form.image" size="80"></el-avatar>
          <span v-else>未设置图片</span>
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="submitForm">确定</el-button>
        </span>
      </template>
    </el-dialog>

    <!-- 图片预览弹窗 -->
    <el-dialog v-model="previewDialogVisible" title="图片预览" width="400px">
      <img :src="previewImage" alt="新闻图片预览" style="width: 100%; border-radius: 8px;" />
    </el-dialog>
  </div>
</template>

<script setup>
import {
  RefreshLeft,
  Plus,
  Edit,
  Delete,
  Document
} from '@element-plus/icons-vue'
import { ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import axios from 'axios'

// 新闻列表数据
const tableData = ref([])
// 分页配置
const currentPage = ref(1)
const pageSize = ref(10)
const background = ref(true)
// 搜索条件
const searchUsername = ref('')
const searchTitle = ref('')
// 弹窗状态
const dialogVisible = ref(false)
const previewDialogVisible = ref(false)
const dialogTitle = ref('')
const formLabelWidth = '100px'
// 预览图片
const previewImage = ref('')
// 表单数据
const form = ref({
  newsId: '',
  username: '',
  title: '',
  content: '',
  image: ''
})
// 批量选择
const multipleSelection = ref([])

// 获取新闻列表
const getNewsList = async () => {
  try {
    const res = await axios.get('/news/list')
    tableData.value = res.data.data.newsList || []
  } catch (err) {
    ElMessage.error('获取新闻列表失败：' + err.message)
  }
}

onMounted(() => {
  getNewsList()
})

// 过滤数据
const filteredData = computed(() => {
  return tableData.value.filter(item =>
    item.username.includes(searchUsername.value) &&
    item.title.includes(searchTitle.value)
  )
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
  searchTitle.value = ''
  currentPage.value = 1
}

// 新增新闻
const handleAdd = () => {
  dialogTitle.value = '新增新闻'
  form.value = {
    username: '',
    title: '',
    content: '',
    image: ''
  }
  dialogVisible.value = true
}

// 编辑新闻
const handleEdit = (row) => {
  dialogTitle.value = '编辑新闻'
  form.value = { ...row }
  dialogVisible.value = true
}

// 提交表单（新增/编辑）
const submitForm = async () => {
  if (!form.value.username || !form.value.content) {
    ElMessage.error('发布用户、标题、内容不能为空')
    return
  }

  try {
    let res
    if (dialogTitle.value === '新增新闻') {
      // 新增新闻
      res = await axios.get('/news/add', {
        params: {
          username: form.value.username,
          title: form.value.title,
          content: form.value.content,
          image: form.value.image
        }
      })
    } else {
      // 编辑新闻
      res = await axios.get('/news/update', {
        params: {
          newsId: form.value.newsId,
          username: form.value.username,
          title: form.value.title,
          content: form.value.content,
          image: form.value.image
        }
      })
    }

    if (res.data.code === 200) {
      ElMessage.success(res.data.message)
      dialogVisible.value = false
      await getNewsList()
    } else {
      ElMessage.error(res.data.message)
    }
  } catch (err) {
    ElMessage.error(`${dialogTitle.value === '新增新闻' ? '新增' : '编辑'}失败：` + err.message)
  }
}

// 删除单条新闻
const handleDelete = (row) => {
  ElMessageBox.confirm('确定删除该新闻吗?', '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      const res = await axios.get('/news/delete', { params: { newsId: row.newsId } })
      if (res.data.code === 200) {
        ElMessage.success('删除成功')
        await getNewsList()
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

// 批量删除新闻
const handleBatchDelete = () => {
  if (multipleSelection.value.length === 0) {
    ElMessage.warning('请至少选择一条数据')
    return
  }

  const newsIds = multipleSelection.value.map(item => item.newsId)
  ElMessageBox.confirm(`确定删除选中的${multipleSelection.value.length}条新闻吗?`, '提示', {
    type: 'warning'
  }).then(async () => {
    try {
      // 批量删除（若后端支持批量接口，可改为一次请求）
      for (const id of newsIds) {
        await axios.get('/news/delete', { params: { newsId: id } })
      }
      ElMessage.success('批量删除成功')
      multipleSelection.value = []
      await getNewsList()
    } catch (err) {
      ElMessage.error('批量删除失败：' + err.message)
    }
  }).catch(() => {
    ElMessage.info('已取消删除')
  })
}

// 图片预览
const handleImagePreview = (url) => {
  previewImage.value = url
  previewDialogVisible.value = true
}

// 选择事件
const handleSelectionChange = (val) => {
  multipleSelection.value = val
}
</script>

<style scoped>
.news-container {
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
