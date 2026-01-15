<template>
  <el-container class="layout-container">
    <el-aside :width="asideWidth" class="aside">
      <div class="logo-box">
        <img v-if="!isCollapse" src="@/assets/ppp.png" class="logo" alt="logo" />
        <div v-else class="logo-text">
          <img src="@/assets/ppplite.png" alt="logo-mini" class="logo-mini" />
        </div>
      </div>

      <el-menu :default-active="activeMenu" class="el-menu-vertical" :collapse="isCollapse"
               :collapse-transition="true" router background-color="#2C3E50" text-color="#E6E9ED"
               active-text-color="#FFFFFF">
        <template v-for="menu in filteredMenuList" :key="menu.index">
          <el-sub-menu v-if="menu.children" :index="menu.index">
            <template #title>
              <el-icon class="menu-icon">
                <component :is="menu.icon" />
              </el-icon>
              <span v-show="!isCollapse">{{ menu.title }}</span>
              <span v-show="isCollapse">{{ menu.title }}</span>
            </template>
            <el-menu-item v-for="child in menu.filteredChildren" :key="child.index" :index="child.index">
              <el-icon>
                <component :is="child.icon" />
              </el-icon>
              <span v-show="!isCollapse">{{ child.title }}</span>
              <span v-show="isCollapse">{{ child.title }}</span>
            </el-menu-item>
          </el-sub-menu>

          <el-menu-item v-else :index="menu.index">
            <el-icon>
              <component :is="menu.icon" />
            </el-icon>
            <span v-show="!isCollapse">{{ menu.title }}</span>
          </el-menu-item>
        </template>
      </el-menu>
    </el-aside>

    <el-container class="main-container">
      <el-header class="header">
        <div class="header-left">
          <el-icon @click="toggleCollapse" class="collapse-btn" :size="22">
            <Expand v-if="isCollapse" />
            <Fold v-else />
          </el-icon>
          <el-breadcrumb separator="/" class="breadcrumb">
            <el-breadcrumb-item v-for="item in breadcrumbList" :key="item.path">
              {{ item.meta?.title || "首页" }}
            </el-breadcrumb-item>
          </el-breadcrumb>
        </div>

        <div class="header-right">
          <el-dropdown trigger="click" :hide-on-click="false">
            <div class="user-info">
              <div class="user-avatar-wrapper">
                <img src="@/assets/1.jpg" class="user-avatar" alt="avatar" />
              </div>
              <span class="user-name">{{ userName }}</span>
              <el-icon class="caret-icon">
                <CaretBottom />
              </el-icon>
            </div>
            <template #dropdown>
              <el-dropdown-menu class="user-dropdown">
                <el-dropdown-item @click="handlePersonal">
                  <el-icon class="mr-2">
                    <User />
                  </el-icon>个人中心
                </el-dropdown-item>
                <el-dropdown-item divided @click="handleLogout">
                  <el-icon class="mr-2">
                    <SwitchButton />
                  </el-icon>退出登录
                </el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <el-main class="main-content" style="padding: 0;">
        <div class="content-wrapper">
          <router-view />
        </div>
      </el-main>

      <el-footer class="footer">
        <p>版权所有  制作</p><!--拿的上学期项目改的-->
      </el-footer>
    </el-container>
  </el-container>
</template>

<script setup>
import {
  ref,
  computed
} from "vue";
import {
  useRouter,
  useRoute
} from "vue-router";
import {
  ElMessage
} from "element-plus";
import {
  Setting,
  User,
  Message,
  Expand,
  Fold,
  SwitchButton,
  CaretBottom
} from "@element-plus/icons-vue";

const router = useRouter();
const route = useRoute();

const isCollapse = ref(false);
const asideWidth = computed(() => (isCollapse.value ? "64px" : "240px"));

const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{"username":"超级管理员","role":"user"}');
const userName = ref(userInfo.realname || userInfo.username);
const userRole = ref(userInfo.role || 'user');

const menuList = ref([
  {
    index: "1",
    title: "系统管理",
    icon: Setting,
    roles: ["user"],
    children: [
      {
        index: "/App/adminuser",
        title: "管理员管理",
        icon: User,
        roles: ["user"]
      },
      {
        index: "/App/gonggao",
        title: "公告管理",
        icon: Message,
        roles: ["user"]
      },
      {
        index: "/App/xinwen",
        title: '新闻管理',
        icon: Message,
        roles: ["user"]
      },
      {
        index: "/App/pinglun",
        title: "评论",
        icon: Message,
        roles: ["user"]
      }
    ]
  }
]);

const filteredMenuList = computed(() => {
  const baseMenu = menuList.value.filter(menu => {
    if (menu.children) {
      const filteredChildren = menu.children.filter(child =>
        child.roles.includes(userRole.value)
      );
      menu.filteredChildren = filteredChildren;
      return filteredChildren.length > 0;
    }
    return menu.roles.includes(userRole.value);
  });
  return baseMenu;
});

const activeMenu = computed(() => route.path);

const breadcrumbList = computed(() => {
  const matched = route.matched.filter((item) => item.meta?.title);

  if (matched.length === 1 && route.path === '/App') {
    return [{
      path: '/App',
      meta: {
        title: '系统首页'
      }
    },
      {
        path: '/App/adminuser',
        meta: {
          title: '管理员管理'
        }
      }
    ];
  }
  return matched;
});

const toggleCollapse = () => {
  isCollapse.value = !isCollapse.value;
};

const handlePersonal = () => {
  ElMessage.info('个人中心功能开发中');
};

const handleLogout = () => {
  localStorage.removeItem('token');
  localStorage.removeItem('userInfo');
  router.push('/login');
  ElMessage.success('退出登录成功');
};
</script>

<style lang="scss" scoped>
$primary: #2C3E50;
$sidebar-bg: #2C3E50;
$sidebar-hover: rgba(255, 255, 255, 0.1);
$sidebar-active: #1A2533;
$text-white: #FFFFFF;
$text-light: #E6E9ED;
$header-bg: #FFFFFF;
$content-bg: #F5F7FA;
$border-color: #E0E6ED;

.layout-container {
  height: 100vh;
  display: flex;
  overflow: hidden;
  font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
  background-color: $content-bg;
}

.aside {
  display: flex;
  flex-direction: column;
  height: 100vh;
  overflow: hidden;
  background: linear-gradient(180deg, $sidebar-bg 0%, #1A2533 100%);
  border-right: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 2px 0 10px rgba(44, 62, 80, 0.15);
}

.aside::-webkit-scrollbar,
.main-content::-webkit-scrollbar {
  width: 6px;
  height: 6px;
}

.aside::-webkit-scrollbar-track,
.main-content::-webkit-scrollbar-track {
  background: rgba(0, 0, 0, 0.05);
}

.aside::-webkit-scrollbar-thumb,
.main-content::-webkit-scrollbar-thumb {
  background: rgba(255, 255, 255, 0.25);
  border-radius: 3px;
}

.aside::-webkit-scrollbar-thumb:hover,
.main-content::-webkit-scrollbar-thumb:hover {
  background: rgba(255, 255, 255, 0.4);
}

.logo-box {
  height: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(0, 0, 0, 0.15);
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  flex-shrink: 0;
  transition: all 0.3s ease;

  .logo {
    height: 42px;
    width: auto;
    transition: all 0.3s ease;
  }

  .logo-text {
    display: flex;
    align-items: center;
    justify-content: center;
  }

  .logo-mini {
    height: 32px;
    width: auto;
    opacity: 0.9;
  }
}

.el-menu-vertical {
  flex: 1;
  border-right: none;
  background: transparent !important;
  padding: 8px 0;
  overflow-y: auto;
  overflow-x: hidden;

  .el-menu-item,
  .el-sub-menu__title {
    height: 44px;
    line-height: 44px;
    margin: 8px 12px;
    border-radius: 8px;
    padding: 0 12px !important;
    transition: all 0.2s ease;
    display: flex;
    align-items: center;
    color: $text-light !important;
    font-size: 14px;
    position: relative;

    &:hover {
      background-color: $sidebar-hover !important;
      color: $text-white !important;
    }

    .menu-icon {
      margin-right: 10px;
      font-size: 18px;
      transition: transform 0.2s;
    }

    span {
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
      transition: all 0.2s ease;
    }

    &.is-active {
      background-color: $sidebar-active !important;
      color: $text-white !important;
      font-weight: 600;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);

      &::before {
        content: '';
        position: absolute;
        left: 0;
        top: 50%;
        transform: translateY(-50%);
        width: 4px;
        height: 24px;
        background: #95A5A6;
        border-radius: 0 2px 2px 0;
      }
    }

    &:hover .menu-icon {
      transform: scale(1.1);
    }
  }

  .el-sub-menu {
    .el-sub-menu__title {
      font-weight: 600;
      color: $text-white !important;
      &:hover {
        background-color: rgba(255, 255, 255, 0.15) !important;
      }
    }

    .el-menu-item {
      padding-left: 48px !important;
      margin: 6px 12px;

      &.is-active {
        font-weight: 500;

        &::before {
          height: 20px;
          background: #BDC3C7;
        }
      }
    }
  }

  &.el-menu--collapse {

    .el-menu-item,
    .el-sub-menu__title {
      justify-content: center;
      padding: 0 !important;
      margin: 8px 0;
      height: 48px;
      min-height: 48px;
      width: 100%;

      .menu-icon {
        margin-right: 0 !important;
        transform: scale(1.1);
      }

      span {
        display: none !important;
        opacity: 0 !important;
        visibility: hidden !important;
        width: 0 !important;
        height: 0 !important;
        font-size: 0 !important;
        line-height: 0 !important;
        padding: 0 !important;
        margin: 0 !important;
        overflow: hidden !important;
        white-space: nowrap !important;
        border: none !important;
      }
    }

    .el-menu-item span,
    .el-sub-menu__title span {
      display: none !important;
    }

    .el-sub-menu {
      .el-menu-item {
        padding-left: 0 !important;
        width: 100%;
      }
    }
  }
}

.main-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.header {
  height: 64px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0 24px;
  background-color: $header-bg;
  border-bottom: 1px solid $border-color;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
  z-index: 100;

  .header-left {
    display: flex;
    align-items: center;
    gap: 16px;

    .collapse-btn {
      cursor: pointer;
      color: #606266;
      padding: 8px;
      border-radius: 6px;
      transition: all 0.2s;
      display: flex;
      align-items: center;
      justify-content: center;

      &:hover {
        background-color: #f5f7fa;
        color: $primary;
        transform: scale(1.05);
      }
    }

    .breadcrumb {
      font-size: 14px;
      color: #909399;

      :deep(.el-breadcrumb__item) {
        .el-breadcrumb__inner {
          color: #909399;
          font-weight: 500;
          transition: color 0.2s;

          &:hover {
            color: $primary;
          }
        }

        &.is-last .el-breadcrumb__inner {
          color: #303133;
          font-weight: 600;
        }
      }
    }
  }

  .header-right {
    .user-info {
      display: flex;
      align-items: center;
      cursor: pointer;
      padding: 6px 12px;
      border-radius: 20px;
      transition: all 0.2s;
      background: transparent;
      border: 1px solid transparent;

      &:hover {
        background-color: #f5f7fa;
        border-color: $border-color;
        transform: translateY(-1px);
      }

      .user-avatar-wrapper {
        padding: 2px;
        border-radius: 50%;
        background: linear-gradient(45deg, #95A5A6, #34495E);
        margin-right: 8px;
      }

      .user-avatar {
        width: 32px;
        height: 32px;
        border-radius: 50%;
        object-fit: cover;
        display: block;
        border: 2px solid white;
      }

      .user-name {
        font-size: 14px;
        color: #303133;
        font-weight: 500;
        max-width: 120px;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
      }

      .caret-icon {
        margin-left: 6px;
        color: #909399;
        transition: transform 0.2s;
      }

      &:hover .caret-icon {
        transform: rotate(180deg);
      }
    }
  }
}

.main-content {
  flex: 1;
  overflow-y: auto;
  background-color: $content-bg;
  position: relative;

  .content-wrapper {
    background: white;
    border-radius: 8px;
    box-shadow: 0 2px 12px rgba(0, 0, 0, 0.04);
    padding: 20px;
    transition: all 0.3s ease;

    :deep(.el-card) {
      border-radius: 8px;
      border: 1px solid $border-color;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05) !important;

      .el-card__header {
        background-color: #fafafa;
        border-bottom: 1px solid $border-color;
        padding: 16px 20px;
        font-weight: 600;
        color: #333333;
      }
    }

    :deep(.el-table) {
      border-radius: 8px;
      overflow: hidden;

      .el-table__header th {
        background-color: #f8f9fa;
        color: #606266;
        font-weight: 600;
        border-bottom: 1px solid $border-color;
      }

      .el-table__body tr:hover td {
        background-color: #f5f7fa !important;
      }

      .el-table__empty-block {
        background-color: #fafafa;
      }
    }

    :deep(.el-pagination) {
      margin-top: 20px;
      padding: 12px 0;
      background: white;
      border-radius: 8px;
      display: flex;
      justify-content: center;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.05);

      .btn-next,
      .btn-prev,
      .el-pager li {
        background-color: white;
        border: 1px solid $border-color;
        color: #606266;
        font-weight: 500;
        min-width: 36px;
        height: 36px;
        line-height: 36px;
        border-radius: 6px;
        margin: 0 4px;

        &:hover {
          color: $primary;
          border-color: $primary;
          background-color: #f5f7fa;
        }
      }

      .el-pager li.active {
        background-color: $primary;
        color: white;
        border-color: $primary;
      }

      .el-input__wrapper {
        border-radius: 6px;
        border: 1px solid $border-color;
        box-shadow: none;

        &:hover {
          border-color: $primary;
        }
      }
    }

    :deep(.el-form) {
      .el-form-item__label {
        font-weight: 600;
        color: #333333;
      }

      .el-input__wrapper,
      .el-select__wrapper,
      .el-date-editor {
        border-radius: 6px;
        border: 1px solid $border-color;
        box-shadow: none;

        &:hover,
        &.is-focus {
          border-color: $primary;
          box-shadow: 0 0 0 2px rgba(44, 62, 80, 0.1);
        }
      }
    }
  }
}

.footer {
  height: 56px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  font-size: 13px;
  color: #909399;
  background-color: $header-bg;
  border-top: 1px solid $border-color;
  padding: 8px 0;
  line-height: 1.6;

  p {
    margin: 0;
    padding: 0;
  }
}

@media (max-width: 1366px) {
  .aside {
    width: v-bind(asideWidth);
  }

  .header {
    padding: 0 16px;
  }

  .main-content .content-wrapper {
    padding: 16px;
  }
}

@media (max-width: 992px) {
  .header-left .breadcrumb {
    display: none;
  }

  .user-name {
    display: none;
  }

  .el-menu-vertical:not(.el-menu--collapse) {
    width: 200px;
  }
}

.user-dropdown {
  border-radius: 8px;
  padding: 6px 0;
  min-width: 180px;
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.12) !important;
  border: 1px solid $border-color;

  .el-dropdown-menu__item {
    padding: 10px 16px;
    font-size: 14px;
    color: #606266;
    transition: all 0.2s;

    &:hover {
      background-color: #f5f7fa;
      color: $primary;
    }

    &.divided {
      margin-top: 4px;
      border-top: 1px solid $border-color;
      padding-top: 8px;
    }
  }
}
</style>
