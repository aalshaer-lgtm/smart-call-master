import { createHashRouter } from "react-router";
import Dashboard from "./pages/Dashboard";
import Permissions from "./pages/Permissions";
import Settings from "./pages/Settings";

export const router = createHashRouter([
  {
    path: "/",
    Component: Dashboard,
  },
  {
    path: "/permissions",
    Component: Permissions,
  },
  {
    path: "/settings",
    Component: Settings,
  },
]);
